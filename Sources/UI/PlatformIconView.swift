import SwiftUI

/// 平台图标：优先使用随插件打包的官方品牌图标（资源名 = 平台 id），
/// 找不到资源时降级为 emoji + 品牌底色，保证离线可用、始终有图标。
struct PlatformIconView: View {
    let platform: SignPlatform
    var size: CGFloat = 40

    private var bundled: UIImage? {
        UIImage(named: platform.id, in: Bundle(for: PlatformIconBundleToken.self), compatibleWith: nil)
    }

    var body: some View {
        ZStack {
            if let img = bundled {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFit()
                    .padding(2)
            } else {
                RoundedRectangle(cornerRadius: 8).fill(Color(hex: platform.colorHex))
                Text(platform.emoji).font(.system(size: size * 0.55))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.22))
    }
}

/// 用于定位资源所在 bundle 的标记类（framework 内）。
private final class PlatformIconBundleToken {}
