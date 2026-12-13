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
                    LabeledContent("当前版本", value: "v1.1.4")
                    Text("只送到签到门口，不碰账号密码，不做代签。")
                        .font(.caption).foregroundColor(.secondary)
                }

                Section("检查更新") {
                    Text("请在 Gnoix「设置 → 插件管理」点右上角刷新按钮检查更新；有新版本会显示「更新」，点它即可自动下载安装，无需手动导入插件包。")
                        .font(.caption).foregroundColor(.secondary)
                    Text("本插件已配置 updateURL（GitHub Releases），宿主会自动比对版本号。")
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

    private func showToast(_ msg: String) {
        toast = msg
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { toast = nil }
    }
}
