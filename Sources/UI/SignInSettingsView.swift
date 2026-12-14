import Foundation
import SwiftUI
import GnoixPluginKit

/// 卡片统一底色（固定浅色，不随宿主深色模式变化）
private struct SignCardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(14)
            .background(AppTheme.card, in: RoundedRectangle(cornerRadius: AppTheme.radius))
            .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.stroke, lineWidth: 1))
    }
}

/// 设置页（精简版）：只保留真正有用的「每日提醒 / 版本 / 检查更新」。
/// v1.1.38：删掉凑数的通知预览、数据说明、云端链接；用最保守的自绘固定色，
/// 不注入 colorScheme environment、不用新版 DatePicker 样式，规避宿主主题冲突闪退。
@MainActor
struct SignInSettingsView: View {
    @ObservedObject var store: SignStore

    @State private var remindTime: Date = Date()
    @State private var remindEnabled = true
    @State private var updateResult: String?
    @State private var toast: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    remindCard
                    aboutCard
                    updateCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(AppTheme.bg.ignoresSafeArea())
            .navigationTitle("签到提醒")
            .navigationBarTitleDisplayMode(.inline)
            .tint(AppTheme.accent)
            .onChange(of: remindEnabled) { _ in saveSettings() }
            .onChange(of: remindTime) { _ in saveSettings() }
            .onAppear {
                remindEnabled = store.state.remindEnabled
                let parts = store.state.remindTime.split(separator: ":")
                if parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]) {
                    var cal = Calendar.current.dateComponents([.year, .month, .day], from: Date())
                    cal.hour = h; cal.minute = m
                    if let d = Calendar.current.date(from: cal) { remindTime = d }
                }
            }
            .overlay(alignment: .bottom) {
                if let toast = toast {
                    Text(toast).font(.subheadline)
                        .foregroundColor(AppTheme.ink)
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(AppTheme.card, in: Capsule())
                        .overlay(Capsule().stroke(AppTheme.stroke, lineWidth: 1))
                        .shadow(radius: 6)
                        .padding(.bottom, 24)
                }
            }
        }
    }

    // MARK: 提醒卡
    private var remindCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Spacer()
                Text("🐱").font(.system(size: 38))
            }
            HStack {
                Text("每日定时提醒").font(.system(size: 18, weight: .bold))
                    .foregroundColor(AppTheme.ink)
                Spacer()
                Toggle("", isOn: $remindEnabled).tint(AppTheme.accent)
                    .labelsHidden()
            }
            Text("修改后立即生效，按手机当地时间每天提醒一次。")
                .font(.caption).foregroundColor(AppTheme.ink2)
            HStack(spacing: 8) {
                presetChip("早八通勤", time: "08:30")
                presetChip("午休顺手", time: "12:30")
                presetChip("睡前防漏", time: "21:30")
            }
            .padding(.vertical, 2)
            HStack {
                Text("自定义时间").font(.subheadline).foregroundColor(AppTheme.ink)
                Spacer()
                DatePicker("", selection: $remindTime, displayedComponents: .hourAndMinute)
                    .labelsHidden()
                    .foregroundColor(AppTheme.ink)
                    .background(AppTheme.accentSoft, in: Capsule())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(SignCardStyle())
    }

    // MARK: 关于 + 崩溃诊断
    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("关于").font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.ink)
            HStack {
                Text("当前版本").foregroundColor(AppTheme.ink)
                Spacer()
                Text("v1.1.39").font(.title3.weight(.bold)).foregroundColor(AppTheme.accent)
            }
            Divider().background(AppTheme.stroke)
            HStack(alignment: .top) {
                Text("上次运行到").foregroundColor(AppTheme.ink)
                Spacer()
                Text(store.diagnosticStage)
                    .font(.caption2.weight(.semibold)).foregroundColor(AppTheme.accent)
                    .multilineTextAlignment(.trailing).lineLimit(3)
            }
            Text("若上次点「平台」闪退，请把上面「上次运行到」的内容截图发我，可精确定位崩溃点。")
                .font(.caption2).foregroundColor(AppTheme.ink2)
            Text("只送到签到门口，不碰账号密码，不做代签。")
                .font(.caption).foregroundColor(AppTheme.ink2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(SignCardStyle())
    }

    // MARK: 检查更新
    private var updateCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("检查更新").font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.ink)
            Button("检查最新版本") { checkUpdate() }.tint(AppTheme.accent)
            if let result = updateResult {
                Text(result)
                    .font(.caption)
                    .foregroundColor(result.contains("已是最新") ? AppTheme.done : AppTheme.accent)
            }
            Text("若提示有新版本，请到 Gnoix「设置 → 插件管理」点右上角刷新，出现「更新」后点它自动安装。")
                .font(.caption2).foregroundColor(AppTheme.ink2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(SignCardStyle())
    }

    private func timeString(_ d: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "HH:mm"
        return f.string(from: d)
    }

    @ViewBuilder
    private func presetChip(_ label: String, time: String) -> some View {
        let parts = time.split(separator: ":").compactMap { Int($0) }
        let active = parts.count == 2 && timeString(remindTime) == time
        VStack(spacing: 3) {
            Text(label).font(.caption2).foregroundColor(AppTheme.ink2)
            Text(time).font(.subheadline.weight(.semibold))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 9)
        .background(active ? AppTheme.accentSoft : AppTheme.card, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12)
            .stroke(active ? AppTheme.accent : AppTheme.stroke, lineWidth: active ? 1.5 : 1))
        .foregroundColor(active ? AppTheme.accent : AppTheme.ink)
        .onTapGesture {
            var cal = Calendar.current.dateComponents([.year, .month, .day], from: Date())
            if parts.count == 2 { cal.hour = parts[0]; cal.minute = parts[1] }
            if let d = Calendar.current.date(from: cal) { remindTime = d }
        }
    }

    private func saveSettings() {
        store.updateRemind(time: timeString(remindTime), enabled: remindEnabled)
        SignServices.scheduleDailyReminder(
            time: timeString(remindTime), enabled: remindEnabled,
            remaining: store.remaining
        )
    }

    private func checkUpdate() {
        updateResult = "正在检查…"
        SignServices.checkUpdate { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let latest):
                    let current = "1.1.39"
                    if isNewer(latest, than: current) {
                        updateResult = "当前 v\(current) · 发现新版本 v\(latest)，请到插件管理更新"
                    } else {
                        updateResult = "当前 v\(current) · 已是最新版本 ✓"
                    }
                case .failure(let e):
                    updateResult = "检查失败：\(e.localizedDescription)"
                }
            }
        }
    }

    private func isNewer(_ remote: String, than local: String) -> Bool {
        func parts(_ v: String) -> [Int] {
            v.split(separator: ".").map { Int($0.trimmingCharacters(in: .letters)) ?? 0 }
        }
        let r = parts(remote), l = parts(local)
        for i in 0..<max(r.count, l.count) {
            let rv = i < r.count ? r[i] : 0, lv = i < l.count ? l[i] : 0
            if rv != lv { return rv > lv }
        }
        return false
    }

    private func showToast(_ msg: String) {
        toast = msg
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { toast = nil }
    }
}
