import SwiftUI

/// 插件自有视觉主题 —— v1.1.42 液态玻璃（Liquid Glass）风格。
///
/// 设计约束（务必保留）：
/// 1. 部署目标 iOS 16.0，原生 .glassEffect 需 iOS 26+ 且有编译/宿主兼容风险，
///    故全量用纯 SwiftUI 自绘半透明渐变 + 高光描边 + 柔和阴影模拟玻璃质感，全版本一致。
/// 2. 不注入 colorScheme environment、不用宿主系统材质（.regularMaterial 等）
///    做主背景——v1.1.32 实测宿主主题冲突会闪退。
/// 3. 所有色值/渐变用计算属性或静态常量，绝不使用 static let 字典的懒初始化
///    （idMap 静态字典曾在动态库触发 SIGTRAP，见 v1.1.38）。
enum AppTheme {
    // MARK: 液态玻璃 · 品牌色（保留琥珀金主色，融入玻璃蓝紫冷调）
    static let accent = Color(hex: "C8913F")
    static let accentSoft = Color(hex: "F3E4C8")

    /// 玻璃染色：极淡冷白蓝，叠在背景光斑上呈半透明质感
    static let glassTint = Color.white.opacity(0.62)
    static let glassTintStrong = Color.white.opacity(0.78)
    /// 玻璃高光描边（顶亮底暗，制造折射边缘）
    static let glassEdgeTop = Color.white.opacity(0.95)
    static let glassEdgeBottom = Color(hex: "FFFFFF").opacity(0.35)
    /// 玻璃内阴影/分隔
    static let glassStroke = Color.white.opacity(0.55)

    // MARK: 背景（冷调渐变，替代原暖米白，玻璃才有对比）
    static let bgTop = Color(hex: "EAF0F7")
    static let bgBottom = Color(hex: "F7F3EC")
    static let bg = Color(hex: "F2F5F9")
    /// 背景装饰光斑（玻璃后方透出的彩色圆）
    static let orbBlue = Color(hex: "BBD4F2").opacity(0.55)
    static let orbPurple = Color(hex: "D9C9F2").opacity(0.45)
    static let orbGold = Color(hex: "F3D9A8").opacity(0.45)

    // MARK: 卡片
    static let card = Color.white.opacity(0.72)
    static let stroke = Color.white.opacity(0.7)
    /// 已签卡片：淡青绿玻璃
    static let doneCard = Color(hex: "DCEFE4").opacity(0.8)

    // MARK: 文字（冷调深灰，玻璃上的高对比）
    static let ink = Color(hex: "2E3440")
    static let ink2 = Color(hex: "8A93A3")

    // MARK: 语义色
    static let done = Color(hex: "4FA97A")
    static let doneSoft = Color(hex: "E3F2E9")
    static let iconYellow = Color(hex: "F5C842")
    static let iconYellowStroke = Color(hex: "E8B62F")
    static let achievedText = Color(hex: "3E7A63")

    /// 大圆角（玻璃更圆润）
    static let radius: CGFloat = 22

    // MARK: 液态玻璃渐变（计算属性，无 static 懒初始化存储）
    /// 玻璃卡片填充：左上亮 → 右下微冷
    static var glassFill: LinearGradient {
        LinearGradient(
            colors: [Color.white.opacity(0.85), Color.white.opacity(0.52)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }

    /// 玻璃高光描边：上部亮白 → 下部淡，模拟玻璃折射边
    static var glassBorder: LinearGradient {
        LinearGradient(
            colors: [glassEdgeTop, glassEdgeBottom, glassEdgeTop.opacity(0.6)],
            startPoint: .top, endPoint: .bottom
        )
    }

    /// 页面背景渐变：冷蓝 → 暖白
    static var pageGradient: LinearGradient {
        LinearGradient(colors: [bgTop, bgBottom], startPoint: .top, endPoint: .bottom)
    }
}

extension Color {
    /// 由 6 位十六进制字符串构造颜色（支持 # 前缀）。
    init(hex: String) {
        let h = hex.trimmingCharacters(in: .alphanumerics.inverted)
        var v: UInt64 = 0
        Scanner(string: h).scanHexInt64(&v)
        let r = Double((v >> 16) & 0xFF) / 255
        let g = Double((v >> 8) & 0xFF) / 255
        let b = Double(v & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

/// 液态玻璃卡片背景：半透明渐变填充 + 高光描边 + 柔和投影。
/// 纯 SwiftUI 自绘，iOS 16+ 可用，不依赖宿主材质与系统主题。
struct GlassCard: ViewModifier {
    var corner: CGFloat = AppTheme.radius
    var tint: Color = AppTheme.card
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: corner)
                    .fill(AppTheme.glassFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: corner)
                    .stroke(AppTheme.glassBorder, lineWidth: 1.2)
            )
            .shadow(color: Color(hex: "9AA8BC").opacity(0.22), radius: 10, x: 0, y: 5)
    }
}

/// 页面背景：冷调渐变 + 三处柔光斑，作为玻璃卡片的透视底层。
/// 用静态形状绘制，无动画、无时序依赖，避免动态库环境的视图树异常。
struct GlassBackground: View {
    var body: some View {
        ZStack {
            AppTheme.pageGradient
            GeometryReader { geo in
                ZStack {
                    Circle().fill(AppTheme.orbBlue).frame(width: 260, height: 260)
                        .blur(radius: 60)
                        .offset(x: -60, y: -40)
                    Circle().fill(AppTheme.orbPurple).frame(width: 220, height: 220)
                        .blur(radius: 65)
                        .offset(x: geo.size.width - 90, y: 120)
                    Circle().fill(AppTheme.orbGold).frame(width: 200, height: 200)
                        .blur(radius: 70)
                        .offset(x: 40, y: geo.size.height - 120)
                }
            }
        }
        .ignoresSafeArea()
    }
}

/// 说明：不直接调用 iOS 26 原生 `.glassEffect`。
/// 原因：本插件部署目标 iOS 16.0，且以动态库形式注入宿主，原生液态玻璃 API
/// 需 iOS 26 SDK 编译、仅在 iOS 26 系统生效；宿主环境未必满足，编译/运行均有风险。
/// 故采用上方 GlassCard / GlassBackground 纯 SwiftUI 自绘方案，全版本一致的玻璃质感，
/// 不依赖宿主材质与系统主题（规避 v1.1.32 宿主主题冲突闪退）。
