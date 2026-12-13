import Foundation
import SwiftUI
import GnoixPluginKit

/// 多页签根视图：签到 / 平台 / 我的。
/// 用 VStack 包 TabView，确保插件自己的 TabBar 独立一行（对齐听书插件做法）。
@MainActor
struct SignInTabView: View {
    @ObservedObject var store: SignStore
    let theme: GnoixThemeProviding

    @State private var selection = 0

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $selection) {
                SignInRootView(store: store, theme: theme)
                    .tabItem { Label("签到", systemImage: "checkmark.circle.fill") }
                    .tag(0)

                PlatformListView(store: store, theme: theme)
                    .tabItem { Label("平台", systemImage: "square.grid.2x2.fill") }
                    .tag(1)

                SignInSettingsView(store: store)
                    .tabItem { Label("我的", systemImage: "person.crop.circle.fill") }
                    .tag(2)
            }
        }
        .tint(AppTheme.accent)
        // 强制插件内部走浅色：AppTheme 是固定暖米白底+暖黑字，若跟随宿主深色模式，
        // 系统会把 Form 行背景渲染成深色，而固定暖黑字在深底上几乎看不清。
        // 用 environment 直接注入(比 preferredColorScheme 更强制，宿主主题盖不回来)。
        .environment(\.colorScheme, .light)
        // 隐藏宿主全局 TabBar，只保留插件自己的一行页签（对齐听书插件）
        .toolbar(.hidden, for: .tabBar)
    }
}
