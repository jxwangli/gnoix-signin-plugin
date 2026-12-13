#!/usr/bin/env bash
# 把编译好的 SignInPlugin.framework 组装成 Gnoix 可导入的 .gnoixplugin 包
# 用法: bash pack.sh <编译产物framework路径> <输出目录>
set -euo pipefail

PLUGIN_FW="$1"
OUT_DIR="$2"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

[[ -d "$PLUGIN_FW" ]] || { echo "❌ 找不到 framework：$PLUGIN_FW"; exit 1; }
mkdir -p "$OUT_DIR"

PKG="$OUT_DIR/SignInPlugin.gnoixplugin"
rm -rf "$PKG" && mkdir -p "$PKG"

cp -R "$PLUGIN_FW" "$PKG/SignInPlugin.framework"
echo "✅ framework 已复制"

EXE="$(python3 - "$ROOT/manifest.json" <<'PY'
import json, sys
print(json.load(open(sys.argv[1], encoding='utf-8'))['binaryPath'].split('/')[-1])
PY
)"
if [[ ! -f "$PKG/SignInPlugin.framework/$EXE" ]]; then
  echo "❌ framework 内找不到可执行文件：$EXE"
  exit 1
fi
echo "✅ 可执行文件：$EXE"

python3 - "$ROOT/manifest.json" "$PKG/manifest.json" "$EXE" <<'PY'
import json, sys
src, dst, exe = sys.argv[1], sys.argv[2], sys.argv[3]
m = json.load(open(src, encoding='utf-8'))
m['apiVersion'] = 1
m['entryClass'] = 'GnoixSignInPlugin'
m['binaryPath'] = f'SignInPlugin.framework/{exe}'
json.dump(m, open(dst,'w',encoding='utf-8'), ensure_ascii=False, indent=2)
print('✅ manifest.json 已生成, binaryPath =', m['binaryPath'])
PY

if [[ -n "${SIGN_IDENTITY:-}" ]]; then
  codesign --force --sign "$SIGN_IDENTITY" --timestamp=none --options runtime "$PKG/SignInPlugin.framework"
  echo "✅ 已签名"
else
  echo "ℹ️ 未设置 SIGN_IDENTITY，Gnoix 导入时会自动递归重签。"
fi

echo ""
echo "🎉 插件包已生成：$PKG"
ls -lh "$PKG"
