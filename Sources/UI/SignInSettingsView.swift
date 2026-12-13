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
                Section("每日提醒") {
                    Toggle("开启提醒", isOn: $remindEnabled)
                    DatePicker("提醒时间", selection: $remindTime, displayedComponents: .hourAndMinute)
                    Text("到点若清单未签完会弹通知。iOS 后台定时可能有延迟，重要签到建议配合系统「提醒事项」兜底。")
                        .font(.caption).foregroundColor(.secondary)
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
                    LabeledContent("当前版本", value: "v1.1.5")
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
            .navigationTitle("签到设置")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") {
                        store.updateRemind(time: timeString(remindTime), enabled: remindEnabled)
                        store.updateCloudURL(cloudURL)
                        SignServices.scheduleDailyReminder(
                            time: timeString(remindTime), enabled: remindEnabled,
                            remaining: store.remaining
                        )
                        dismiss()
                    }
                }
            }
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

    private func checkUpdate() {
        updateResult = "正在检查…"
        SignServices.checkUpdate { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let latest):
                    let current = "1.1.5"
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

    /// 简单 SemVer 比较：支持 1.1.5 vs 1.1.10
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
