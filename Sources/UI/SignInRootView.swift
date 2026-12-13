import Foundation
import SwiftUI
import UIKit
import GnoixPluginKit

/// 签到清单主页：进度条 + 今日清单（已签沉底）+ 接力 + 全部平台管理入口
@MainActor
struct SignInRootView: View {
    @ObservedObject var store: SignStore
    let theme: GnoixThemeProviding

    @State private var showSettings = false
    @State private var showPlatformManage = false
    @State private var relayActive = false
    @State private var relayQueue: [String] = []
    @State private var relayIndex = 0
    @State private var toastMessage: String?
    @Environment(\.scenePhase) private var scenePhase

    private var selected: [SignPlatform] { store.selectedPlatforms }
    private var sortedSelected: [SignPlatform] {
        selected.sorted { a, b in
            let sa = store.isSigned(a.id), sb = store.isSigned(b.id)
            if sa != sb { return !sa }   // 未签在前
            return false
        }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                List {
                    Section {
                        progressCard
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }

                    Section {
                        if selected.isEmpty {
                            Text("清单还是空的\n去下方「全部平台」点＋添加常用平台")
                                .font(.subheadline).foregroundColor(.secondary)
                                .multilineTextAlignment(.center).frame(maxWidth: .infinity)
                                .padding(.vertical, 20)
                        } else {
                            ForEach(sortedSelected) { p in
                                todayRow(p)
                            }
                        }
                    } header: {
                        Text("今日清单")
                    } footer: {
                        Text("只负责把您送到签到页门口，最后一下请自己点。不碰账号密码，不会黑号。")
                    }

                    ForEach(groupByCategory(store.state.platforms)) { group in
                        Section {
                            ForEach(group.platforms) { p in
                                allRow(p)
                            }
                        } header: {
                            HStack(spacing: 6) {
                                Text(group.category.rawValue)
                                Text("\(group.platforms.count)").font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)

                if relayActive { relayBar }

                if let msg = toastMessage {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                        Text(msg).font(.subheadline.weight(.semibold))
                    }
                    .padding(.horizontal, 16).padding(.vertical, 12)
                    .background(.regularMaterial, in: Capsule())
                    .shadow(radius: 6)
                    .padding(.bottom, relayActive ? 108 : 24)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .animation(.spring(response: 0.3), value: toastMessage)
                }
            }
            .navigationTitle("签到")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button { showPlatformManage = true } label: {
                            Label("平台管理", systemImage: "square.stack.3d.up")
                        }
                        Button { showSettings = true } label: {
                            Label("设置", systemImage: "gearshape")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showSettings) { SignInSettingsView(store: store) }
            .sheet(isPresented: $showPlatformManage) { PlatformManageView(store: store) }
            .onChange(of: scenePhase) { phase in
                if phase == .active { store.ensureToday() }
            }
            .onAppear {
                SignServices.requestNotifyAuthorization()
                refreshReminder()
            }
        }
    }

    // MARK: 进度卡
    private var progressCard: some View {
        VStack(spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(store.signedCount)").font(.system(size: 30, weight: .bold))
                Text("/ \(selected.count) 今天已签").font(.subheadline).foregroundColor(.secondary)
                Spacer()
                Button {
                    startRelay()
                } label: {
                    Label("接力", systemImage: "play.fill")
                        .font(.subheadline.weight(.semibold))
                }
                .buttonStyle(.borderedProminent)
                .tint(theme.accentColor)
                .disabled(store.remaining == 0)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.secondary.opacity(0.15))
                    Capsule().fill(theme.accentColor)
                        .frame(width: geo.size.width * (selected.isEmpty ? 0 : CGFloat(store.signedCount) / CGFloat(selected.count)))
                }
            }
            .frame(height: 6)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))
        .padding(.horizontal, 16)
    }

    // MARK: 今日清单行
    private func todayRow(_ p: SignPlatform) -> some View {
        let signed = store.isSigned(p.id)
        return HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(Color(hex: p.colorHex))
                Text(p.emoji).font(.system(size: 22))
            }.frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(p.name).font(.body.weight(.semibold))
                    .strikethrough(signed).foregroundColor(signed ? .secondary : .primary)
                Text(p.desc).font(.caption).foregroundColor(.secondary)
            }
            Spacer()
            Button("网页") { SignServices.openWeb(p) }
                .buttonStyle(.bordered).font(.caption)
            Button(signed ? "再开" : "去签到") { SignServices.openApp(p) }
                .buttonStyle(.borderedProminent).tint(theme.accentColor).font(.caption)
            Button {
                let nowSigned = markSigned(p.id)
                if nowSigned { feedback("\(p.name) 签到完成 ✓") }
            } label: {
                Image(systemName: signed ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(signed ? .green : .secondary).font(.title3)
            }.buttonStyle(.plain)
        }
        .opacity(signed ? 0.55 : 1)
    }

    // MARK: 全部平台行（勾选是否加入清单）
    private func allRow(_ p: SignPlatform) -> some View {
        let on = store.isSelected(p.id)
        return HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8).fill(Color(hex: p.colorHex))
                Text(p.emoji).font(.system(size: 18))
            }.frame(width: 30, height: 30)
            Text(p.name).font(.subheadline)
            Spacer()
            Button {
                store.toggleSelect(p.id); refreshReminder()
            } label: {
                Image(systemName: on ? "checkmark.circle.fill" : "plus.circle")
                    .foregroundColor(on ? theme.accentColor : .secondary).font(.title3)
            }.buttonStyle(.plain)
        }
    }

    // MARK: 接力浮层
    private var relayBar: some View {
        VStack(spacing: 10) {
            if relayIndex < relayQueue.count,
               let p = store.platform(id: relayQueue[relayIndex]) {
                Text("第 \(relayIndex + 1)/\(relayQueue.count) 个 · \(p.emoji) \(p.name)")
                    .font(.subheadline.weight(.semibold))
            }
            HStack {
                Button("跳过") { advanceRelay(mark: false) }
                    .buttonStyle(.bordered)
                Button("已签·下一个") { advanceRelay(mark: true) }
                    .buttonStyle(.borderedProminent).tint(theme.accentColor)
                Button { relayActive = false } label: {
                    Image(systemName: "xmark.circle.fill").foregroundColor(.secondary)
                }.buttonStyle(.plain)
            }
        }
        .padding(14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .shadow(radius: 8)
        .padding(.horizontal, 16)
    }

    private func startRelay() {
        relayQueue = store.selectedPlatforms.filter { !store.isSigned($0.id) }.map { $0.id }
        guard !relayQueue.isEmpty else { return }
        relayIndex = 0
        relayActive = true
        openCurrentRelay()
    }

    private func openCurrentRelay() {
        guard relayIndex < relayQueue.count, let p = store.platform(id: relayQueue[relayIndex]) else {
            relayActive = false
            refreshReminder()
            feedback("今日清单全部完成 🎉")
            return
        }
        if !store.isSigned(p.id) { SignServices.openApp(p) }
    }

    private func advanceRelay(mark: Bool) {
        if mark, relayIndex < relayQueue.count {
            let id = relayQueue[relayIndex]
            store.markSigned(id)
            if let p = store.platform(id: id) { feedback("\(p.name) 签到完成 ✓") }
        }
        relayIndex += 1
        openCurrentRelay()
    }

    /// 切换某个平台的已签状态，返回切换后是否为「已签」
    @discardableResult
    private func markSigned(_ id: String) -> Bool {
        let wasSigned = store.isSigned(id)
        store.toggleSigned(id)
        refreshReminder()
        // 手动勾选完成最后一个时，延迟给一个汇总提示
        if !wasSigned && store.remaining == 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                feedback("今日清单全部完成 🎉")
            }
        }
        return !wasSigned
    }

    /// 签到反馈：轻震动 + toast 提示
    private func feedback(_ message: String) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        toastMessage = message
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            if toastMessage == message { toastMessage = nil }
        }
    }

    private func refreshReminder() {
        SignServices.scheduleDailyReminder(
            time: store.state.remindTime,
            enabled: store.state.remindEnabled,
            remaining: store.remaining
        )
    }
}

// MARK: - Color(hex:) 便捷构造
extension Color {
    init(hex: String) {
        let h = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        Scanner(string: h).scanHexInt64(&rgb)
        self.init(
            red: Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue: Double(rgb & 0xFF) / 255
        )
    }
}
