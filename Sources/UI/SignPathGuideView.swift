import SwiftUI

/// 签到路径引导卡：非直达平台点击「去签到」时弹出。
/// 明确告知用户「插件只负责打开 App 并指路，签到需在本机 App 内完成」，
/// 并逐步列出精确签到路径，用户照着点即可。
struct SignPathGuideView: View {
    let platform: SignPlatform
    @Environment(\.dismiss) private var dismiss

    private var steps: [String] { SignGuide.steps(for: platform) }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 标题行
            HStack(spacing: 12) {
                PlatformIconView(platform: platform, size: 46)
                VStack(alignment: .leading, spacing: 3) {
                    Text("\(platform.name)签到路径").font(.system(size: 18, weight: .bold))
                        .foregroundColor(AppTheme.ink)
                    Text("打开 App 后，按下面步骤点")
                        .font(.caption).foregroundColor(AppTheme.ink2)
                }
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark.circle.fill").font(.system(size: 22))
                        .foregroundColor(AppTheme.ink2)
                }
                .buttonStyle(.plain)
            }

            // 步骤列表
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(steps.enumerated()), id: \.offset) { idx, step in
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().fill(AppTheme.accentSoft)
                            Text("\(idx + 1)").font(.caption2.weight(.bold))
                                .foregroundColor(AppTheme.accent)
                        }
                        .frame(width: 24, height: 24)
                        Text(step).font(.subheadline).foregroundColor(AppTheme.ink)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 8)
                    if idx < steps.count - 1 {
                        Rectangle().fill(AppTheme.stroke).frame(width: 1, height: 6)
                            .padding(.leading, 11)
                    }
                }
            }
            .padding(12)
            .background(AppTheme.glassFill, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppTheme.glassBorder, lineWidth: 1.2))

            // 说明
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "info.circle.fill").font(.subheadline)
                    .foregroundColor(AppTheme.ink2)
                Text("插件只负责打开 App 并指路，签到需在本机 App 内完成；第三方无法代签。路径以当前 App 版本为准，若入口有变请以 App 实际界面为准。")
                    .font(.caption2).foregroundColor(AppTheme.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // 操作按钮
            HStack(spacing: 12) {
                Button { dismiss() } label: {
                    Text("知道了").font(.subheadline.weight(.semibold))
                        .foregroundColor(AppTheme.ink)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(AppTheme.glassFill, in: Capsule())
                        .overlay(Capsule().stroke(AppTheme.glassBorder, lineWidth: 1))
                }
                Button {
                    SignServices.openApp(platform)
                    dismiss()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.up.right.square")
                        Text("打开\(platform.name)").font(.subheadline.weight(.semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(AppTheme.accent, in: Capsule())
                }
            }
        }
        .padding(20)
        .background(GlassBackground())
    }
}
