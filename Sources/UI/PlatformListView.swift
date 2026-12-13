import Foundation
import SwiftUI
import GnoixPluginKit

/// 平台页（v1.1.38 极简止血版）：
/// 连续多版「点平台闪退」，诊断 trace 停在「平台页:body」附近。
/// 静态排查已排除：重复 id / 越界 / 图标损坏 / 颜色解析 / 主题注入 / 强解包。
/// 本版把平台页砍到最保守：ScrollView + VStack + ForEach(下标 id) + 纯 Text 行，
/// 去掉 NavigationStack / List / 分类 chips / 图标资源加载 / SignGuide.guide / 搜索焦点，
/// 只保留核心「显示平台名 + 点击勾选」。逐层埋 trace，崩溃后到「我的」页看停在哪一层。
@MainActor
struct PlatformListView: View {
    @ObservedObject var store: SignStore
    let theme: GnoixThemeProviding

    private var platforms: [SignPlatform] { store.uniquePlatforms }

    var body: some View {
        let _ = store.trace("平台页:body")
        return ScrollView {
            VStack(spacing: 10) {
                ForEach(Array(platforms.enumerated()), id: \.offset) { idx, p in
                    platformRow(p, idx: idx)
                }
            }
            .padding(16)
        }
        .background(AppTheme.bg)
        .task { store.trace("平台页-渲染完成-OK") }
    }

    private func platformRow(_ p: SignPlatform, idx: Int) -> some View {
        let _ = store.trace("平台页:行[\(idx)]\(p.id)")
        return HStack(spacing: 10) {
            Text(p.emoji).font(.title3)
            Text(p.name).font(.subheadline).foregroundColor(AppTheme.ink)
            Spacer()
            if store.isSelected(p.id) {
                Text("✓").font(.subheadline.weight(.bold)).foregroundColor(AppTheme.done)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { store.toggleSelect(p.id) }
    }
}
