import Foundation
import SwiftUI
import UIKit
import GnoixPluginKit

/// 签到清单主页：暖色卡片风格（对齐参考 App）。
/// 顶部进度横幅 + 我的签到清单（已签沉底）+ 接力，只跳转不代签。
@MainActor
struct SignInRootView: View {
    @ObservedObject var store: SignStore
    let theme: GnoixThemeProviding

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
                ScrollView {
                    VStack(spacing: 16) {
                        progressBanner
                        listSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, relayActive ? 110 : 32)
                }
                .background(AppTheme.bg.ignoresSafeArea())

                if relayActive { relayBar }

                if let msg = toastMessage {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(AppTheme.done)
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
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppTheme.bg, for: .navigationBar)
            .onChange(of: scenePhase) { phase in
                if phase == .active { store.ensureToday() }
            }
            .onAppear {
                SignServices.requestNotifyAuthorization()
                refreshReminder()
            }
        }
    }

    // MARK: 顶部进度横幅
    private var progressBanner: some View {
        let done = store.signedCount
        let total = selected.count
        let finished = total > 0 && done == total
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: finished ? "checkmark.seal.fill" : "calendar.badge.clock")
                            .foregroundColor(finished ? AppTheme.done : AppTheme.accent)
                        Text(finished ? "今天全签完啦！" : (total == 0 ? "先添加常用平台" : "还差 \(total - done) 项没签"))
                            .font(.headline).foregroundColor(AppTheme.ink)
                    }
                    Text(finished ? "明天见，辛苦啦 🐱" : "点平台右侧去签到，签完自动沉底")
                        .font(.caption).foregroundColor(AppTheme.ink2)
                }
                Spacer()
                Text("🐱").font(.system(size: 34))
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(AppTheme.accentSoft)
                    Capsule().fill(finished ? AppTheme.done : AppTheme.accent)
                        .frame(width: geo.size.width * (total == 0 ? 0 : CGFloat(done) / CGFloat(total)))
                }
            }
            .frame(height: 8)

            HStack {
                Text("已签 \(done) / \(total)").font(.caption.weight(.semibold))
                    .foregroundColor(AppTheme.ink2)
                Spacer()
                Button { startRelay() } label: {
                    Label("接力签到", systemImage: "play.fill")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.accent)
                .disabled(store.remaining == 0)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.radius)
                .fill(AppTheme.card)
                .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.stroke, lineWidth: 1))
                .shadow(color: AppTheme.stroke.opacity(0.5), radius: 6, x: 0, y: 2)
        )
    }

    // MARK: 我的签到清单
    private var listSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("我的签到").font(.headline).foregroundColor(AppTheme.ink)
                Spacer()
                Text("已签 \(store.signedCount)/\(selected.count) · 未签优先")
                    .font(.caption2).foregroundColor(AppTheme.ink2)
            }
            .padding(.horizontal, 4)

            if selected.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "square.grid.2x2.fill").font(.system(size: 30))
                        .foregroundColor(AppTheme.accent)
                    Text("清单还是空的").font(.subheadline.weight(.semibold))
                    Text("去「平台」页签点 ＋ 添加常用平台")
                        .font(.caption).foregroundColor(AppTheme.ink2)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 36)
                .background(cardBackground)
            } else {
                VStack(spacing: 10) {
                    ForEach(sortedSelected) { p in
                        todayRow(p)
                    }
                }
            }
        }
    }

    // MARK: 清单行
    private func todayRow(_ p: SignPlatform) -> some View {
        let signed = store.isSigned(p.id)
        return HStack(spacing: 12) {
            PlatformIconView(platform: p, size: 42)

            VStack(alignment: .leading, spacing: 3) {
                Text(p.name).font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.ink)
                Text(p.desc).font(.caption2).foregroundColor(AppTheme.ink2)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)

            if signed {
                Text("已签")
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(AppTheme.done)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(AppTheme.doneSoft, in: Capsule())
            } else {
                Button { SignServices.openApp(p) } label: {
                    Text("去签到").font(.caption2.weight(.semibold))
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.accent)
                .clipShape(Capsule())
            }

            Button {
                let nowSigned = markSigned(p.id)
                if nowSigned { feedback("\(p.name) 签到完成 ✓") }
            } label: {
                Image(systemName: signed ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(signed ? AppTheme.done : AppTheme.ink2)
                    .font(.title3)
            }.buttonStyle(.plain)
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
        .background(cardBackground)
        .opacity(signed ? 0.72 : 1)
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: AppTheme.radius)
            .fill(AppTheme.card)
            .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.stroke, lineWidth: 1))
            .shadow(color: AppTheme.stroke.opacity(0.45), radius: 4, x: 0, y: 2)
    }

    // MARK: 接力浮层
    private var relayBar: some View {
        VStack(spacing: 10) {
            if relayIndex < relayQueue.count,
               let p = store.platform(id: relayQueue[relayIndex]) {
                Text("第 \(relayIndex + 1)/\(relayQueue.count) 个 · \(p.name)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.ink)
            }
            HStack {
                Button("跳过") { advanceRelay(mark: false) }
                    .buttonStyle(.bordered)
                Button("已签·下一个") { advanceRelay(mark: true) }
                    .buttonStyle(.borderedProminent).tint(AppTheme.accent)
                Button { relayActive = false } label: {
                    Image(systemName: "xmark.circle.fill").foregroundColor(AppTheme.ink2)
                }.buttonStyle(.plain)
            }
        }
        .padding(14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: AppTheme.radius))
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
