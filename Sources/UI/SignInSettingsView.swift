import Foundation
import SwiftUI
import GnoixPluginKit

/// 设置：提醒时间/开关、云端链接、数据导出、关于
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
            Form {
                // 提醒卡：顶部猫咪 + 说明 + 开关 + 预设胶囊 + 自定义
                Section {
                    HStack {
                        Spacer()
                        Text("🐱").font(.system(size: 38))
                    }
                    .padding(.bottom, -6)

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("每日定时提醒").font(.system(size: 18, weight: .bold))
                                .foregroundColor(AppTheme.ink)
                            Spacer()
                            Toggle("", isOn: $remindEnabled).tint(AppTheme.accent)
                                .labelsHidden()
                        }
                        Text("修改后立即生效，按手机当地时间每天提醒一次。")
                            .font(.caption).foregroundColor(AppTheme.ink2)
                    }
                    .padding(.bottom, 4)

                    HStack(spacing: 8) {
                        presetChip("早八通勤", time: "08:30")
                        presetChip("午休顺手", time: "12:30")
                        presetChip("睡前防漏", time: "21:30")
                    }
                    .padding(.vertical, 4)

                    HStack {
                        Text("自定义时间").font(.subheadline).foregroundColor(AppTheme.ink)
                        Spacer()
                        DatePicker("", selection: $remindTime, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                            .background(AppTheme.accentSoft, in: Capsule())
                    }
                }

                // 通知预览卡
                Section {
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
                }

                Section("云端链接") {
                    TextField("配置地址（https://.../links.json）", text: $cloudURL)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                    Button("拉取并更新链接") { pullCloud() }
                    Text("格式为数组：[{\"id\":\"jd\",\"scheme\":\"...\",\"web\":\"...\"}]。活动页改版后在此统一更新，无需重装插件。")
                        .font(.caption).foregroundColor(.secondary)
                }

                Section("数据") {
                    Text("清单与签到状态本地持久化，跨天自动重置已签。切换设备可用宿主的数据导出，或重新勾选平台。")
                        .font(.caption).foregroundColor(.secondary)
                }

                Section("关于") {
                    LabeledContent("当前版本", value: "v1.1.18")
                    Text("只送到签到门口，不碰账号密码，不做代签。")
                        .font(.caption).foregroundColor(.secondary)
                }

                Section("检查更新") {
                    Button("检查最新版本") { checkUpdate() }
                    if let result = updateResult {
                        Text(result)
                            .font(.caption)
                            .foregroundColor(result.contains("已是最新") ? .green : .orange)
                    }
                    Text("若提示有新版本，请到 Gnoix「设置 → 插件管理」点右上角刷新，出现「更新」后点它自动安装。若这里能查到新版本、但插件管理里没有「更新」按钮，说明你装的是旧版插件（无 updateURL），需先手动导入一次本安装包。")
                        .font(.caption2).foregroundColor(.secondary)
                }
            }
            .navigationTitle("签到提醒")
            .navigationBarTitleDisplayMode(.inline)
            .scrollContentBackground(.hidden)
            .background(AppTheme.bg.ignoresSafeArea())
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
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(.regularMaterial, in: Capsule())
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
                    let current = "1.1.18"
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
