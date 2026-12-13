import SwiftUI

/// 插件自有视觉主题（对齐参考 App「轻简签到」：暖米白底 + 琥珀金 + 大圆角卡片）。
/// 不依赖宿主 accentColor，保证在任何宿主主题下都保持一致的温暖观感。
enum AppTheme {
    /// 琥珀金主色（按钮、进度、强调）
    static let accent = Color(hex: "C8913F")
    /// 强调色浅底（胶囊标签背景）
    static let accentSoft = Color(hex: "F3E4C8")
    /// 页面暖米白背景
    static let bg = Color(hex: "FBF7EF")
    /// 卡片纯白
    static let card = Color.white
    /// 卡片暖棕细描边
    static let stroke = Color(hex: "EDE2CF")
    /// 主文字（暖黑）
    static let ink = Color(hex: "3A332A")
    /// 次级文字
    static let ink2 = Color(hex: "9A8F7E")
    /// 已签/成功绿
    static let done = Color(hex: "7FA05A")
    static let doneSoft = Color(hex: "E7EFDC")
    /// 顶部图标亮黄底（对齐参考 App 的 ✅ 方块）
    static let iconYellow = Color(hex: "F5C842")
    /// 顶部图标黄底描边
    static let iconYellowStroke = Color(hex: "E8B62F")
    /// 达成标签深青绿
    static let achievedText = Color(hex: "5B7A55")
    /// 签完卡片浅绿底
    static let doneCard = Color(hex: "EAF1E2")
    /// 大圆角
    static let radius: CGFloat = 18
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
