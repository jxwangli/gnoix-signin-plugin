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

/// 设置：提醒时间/开关、云端链接、数据、关于
/// v1.1.33：由系统 Form 改为全自绘 ScrollView + 固定色卡片。
/// 原因：宿主深色模式下系统 Form 材质会把行背景染深，而 AppTheme 固定暖黑字在深底看不清；
/// 又不能在宿主注入主题的动态库里覆盖 colorScheme environment（v1.1.32 打开即闪退）。
/// 自绘卡片 + 固定色既不闪退，也保证任何宿主主题下都清晰。
@MainActor
struct SignInSettingsView: View {
    @ObservedObject var store: SignStore
    @Environment(\.dismiss) private var dismiss

    @State private var remindTime: Date = Date()
    @State private var remindEnabled = true
    @State private var cloudURL = ""
    @State private var toast: String?
    @State private var updateResult: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    remindCard
                    notifyCard
                    cloudCard
                    dataCard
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
            .toolbarBackground(AppTheme.bg, for: .navigationBar)
            .tint(AppTheme.accent)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Text("自动保存").font(.caption2.weight(.semibold))
                        .foregroundColor(AppTheme.achievedText)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(AppTheme.card, in: Capsule())
                        .overlay(Capsule().stroke(AppTheme.stroke, lineWidth: 1))
                }
            }
            .onChange(of: remindEnabled) { _ in saveSettings() }
            .onChange(of: remindTime) { _ in saveSettings() }
            .onChange(of: cloudURL) { _ in saveSettings() }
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
            .onAppear {
                remindEnabled = store.state.remindEnabled
                cloudURL = store.state.cloudURL
                let parts = store.state.remindTime.split(separator: ":")
                if parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]) {
                    var cal = Calendar.current.dateComponents([.year, .month, .day], from: Date())
                    cal.hour = h; cal.minute = m
                    if let d = Calendar.current.date(from: cal) { remindTime = d }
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
                    .datePickerStyle(.compact)
                    .foregroundColor(AppTheme.ink)
                    .background(AppTheme.accentSoft, in: Capsule())
            }
        }
        .modifier(SignCardStyle())
    }

    // MARK: 通知预览卡
    private var notifyCard: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(AppTheme.iconYellow)
                Image(systemName: "checkmark").font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            }
            .frame(width: 36, height: 36)
            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text("轻松签到 · 通知预览").font(.subheadline.weight(.semibold))
                        .foregroundColor(AppTheme.ink)
                    Spacer()
                    Text("00:00").font(.caption2).foregroundColor(AppTheme.ink2)
                }
                Text("喵～今天还有签到没领完，花 30 秒顺手打个卡吧！")
                    .font(.caption).foregroundColor(AppTheme.ink2)
            }
        }
        .modifier(SignCardStyle())
    }

    // MARK: 云端链接卡
    private var cloudCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("云端链接").font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.ink)
            TextField("配置地址（https://.../links.json）", text: $cloudURL)
                .textInputAutocapitalization(.never).autocorrectionDisabled()
                .foregroundColor(AppTheme.ink)
                .padding(10)
                .background(AppTheme.bg, in: RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(AppTheme.stroke, lineWidth: 1))
            Button("拉取并更新链接") { pullCloud() }.tint(AppTheme.accent)
            Text("格式为数组：[{\"id\":\"jd\",\"scheme\":\"...\",\"web\":\"...\"}]。活动页改版后在此统一更新，无需重装插件。")
                .font(.caption).foregroundColor(AppTheme.ink2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(SignCardStyle())
    }

    // MARK: 数据卡
    private var dataCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("数据").font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.ink)
            Text("清单与签到状态本地持久化，跨天自动重置已签。切换设备可用宿主的数据导出，或重新勾选平台。")
                .font(.caption).foregroundColor(AppTheme.ink2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(SignCardStyle())
    }

    // MARK: 关于卡
    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("关于").font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.ink)
            HStack {
                Text("当前版本").foregroundColor(AppTheme.ink)
                Spacer()
                Text("v1.1.33").foregroundColor(AppTheme.ink2)
            }
            Text("只送到签到门口，不碰账号密码，不做代签。")
                .font(.caption).foregroundColor(AppTheme.ink2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(SignCardStyle())
    }

    // MARK: 检查更新卡
    private var updateCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("检查更新").font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.ink)
            Button("检查最新版本") { checkUpdate() }.tint(AppTheme.accent)
            if let result = updateResult {
                Text(result)
                    .font(.caption)
                    .foregroundColor(result.contains("已是最新") ? AppTheme.done : AppTheme.accent)
            }
            Text("若提示有新版本，请到 Gnoix「设置 → 插件管理」点右上角刷新，出现「更新」后点它自动安装。若这里能查到新版本、但插件管理里没有「更新」按钮，说明你装的是旧版插件（无 updateURL），需先手动导入一次本安装包。")
                .font(.caption2).foregroundColor(AppTheme.ink2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(SignCardStyle())
    }

    private func timeString(_ d: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "HH:mm"
        return f.string(from: d)
    }

    /// 预设提醒时间胶囊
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

    private func pullCloud() {
        SignServices.fetchCloudLinks(urlString: cloudURL) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let arr):
                    store.applyCloudLinks(arr)
                    showToast("链接已更新 ✓")
                case .failure(let e):
                    showToast("拉取失败：\(e.localizedDescription)")
                }
            }
        }
    }

    /// 页签内即时保存：设置变化即生效，无需「完成」按钮
    private func saveSettings() {
        store.updateRemind(time: timeString(remindTime), enabled: remindEnabled)
        store.updateCloudURL(cloudURL)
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
                    let current = "1.1.33"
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

    /// 简单 SemVer 比较：支持 1.1.5 vs 1.1.12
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
