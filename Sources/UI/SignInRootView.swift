import Foundation
import SwiftUI
import UIKit
import GnoixPluginKit

/// 签到清单主页：对齐参考 App「轻松签到」细节——自定义顶栏 + 今日达成横幅 + 清单。
@MainActor
struct SignInRootView: View {
    @ObservedObject var store: SignStore
    let theme: GnoixThemeProviding

    @State private var relayActive = false
    @State private var relayQueue: [String] = []
    @State private var relayIndex = 0
    @State private var toastMessage: String?
    @State private var showManage = false
    @State private var guidePlatform: SignPlatform?
    @Environment(\.scenePhase) private var scenePhase

    private var selected: [SignPlatform] { store.selectedPlatforms }
    private var sortedSelected: [SignPlatform] {
        selected.sorted { a, b in
            let sa = store.isSigned(a.id), sb = store.isSigned(b.id)
            if sa != sb { return !sa }   // 未签在前
            return false
        }
    }

    private var todayText: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日 EEEE"
        return f.string(from: Date())
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(spacing: 16) {
                        headerBar
                        progressBanner
                        listSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 4)
                    .padding(.bottom, relayActive ? 110 : 32)
                }
                .background(GlassBackground())

                if relayActive { relayBar }

                if let msg = toastMessage {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(AppTheme.done)
                        Text(msg).font(.subheadline.weight(.semibold))
                            .foregroundColor(AppTheme.ink)
                    }
                    .padding(.horizontal, 16).padding(.vertical, 12)
                    .background(AppTheme.glassFill, in: Capsule())
                    .overlay(Capsule().stroke(AppTheme.glassBorder, lineWidth: 1))
                    .shadow(color: Color(hex: "9AA8BC").opacity(0.25), radius: 8, x: 0, y: 4)
                    .padding(.bottom, relayActive ? 108 : 24)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .animation(.spring(response: 0.3), value: toastMessage)
                }
            }
            .navigationTitle("签到")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppTheme.bgTop.opacity(0.9), for: .navigationBar)
            .toolbar(.hidden, for: .navigationBar)
            .onChange(of: scenePhase) { phase in
                if phase == .active { store.ensureToday() }
            }
            .onAppear {
                SignServices.requestNotifyAuthorization()
                refreshReminder()
            }
            .sheet(isPresented: $showManage) {
                PlatformManageView(store: store)
            }
            .sheet(item: $guidePlatform) { p in
                SignPathGuideView(platform: p)
            }
        }
    }

    // MARK: 自定义顶栏（黄✅方块 + 轻松签到 + 日期 + 头像）
    private var headerBar: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 11).fill(AppTheme.iconYellow)
                Image(systemName: "checkmark").font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
            }
            .frame(width: 38, height: 38)
            .overlay(RoundedRectangle(cornerRadius: 11).stroke(AppTheme.iconYellowStroke, lineWidth: 1))

            VStack(alignment: .leading, spacing: 1) {
                Text("轻松签到").font(.system(size: 20, weight: .bold)).foregroundColor(AppTheme.ink)
                Text(todayText).font(.caption2).foregroundColor(AppTheme.ink2)
            }
            Spacer()
            // 头像入口：进入设置/提醒
            NavigationLink {
                SignInSettingsView(store: store)
            } label: {
                ZStack {
                    Circle().fill(Color.white.opacity(0.85))
                    Image(systemName: "person.fill").font(.system(size: 16))
                        .foregroundColor(AppTheme.ink2)
                }
                .frame(width: 38, height: 38)
                .overlay(Circle().stroke(AppTheme.glassBorder, lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 4)
    }

    // MARK: 顶部进度横幅
    private var progressBanner: some View {
        let done = store.signedCount
        let total = selected.count
        let finished = total > 0 && done == total
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    // 今日达成 标签
                    HStack(spacing: 4) {
                        Image(systemName: "bolt.fill").font(.system(size: 10))
                        Text(finished ? "今日达成" : "今日进度")
                            .font(.caption2.weight(.semibold))
                    }
                    .foregroundColor(AppTheme.achievedText)
                    .padding(.horizontal, 9).padding(.vertical, 4)
                    .background(AppTheme.achievedText.opacity(0.12), in: Capsule())

                    Text(finished ? "全部签完啦！" : (total == 0 ? "先添加常用平台" : "还差 \(total - done) 项没签"))
                        .font(.system(size: 19, weight: .bold)).foregroundColor(AppTheme.ink)
                    Text("已确认 \(done)/\(total) 项 · 点「去签到」一键直达")
                        .font(.caption).foregroundColor(AppTheme.ink2)
                }
                Spacer()
                Text("🐱").font(.system(size: 40))
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(AppTheme.accentSoft)
                    Capsule().fill(finished ? AppTheme.done : AppTheme.accent)
                        .frame(width: geo.size.width * (total == 0 ? 0 : CGFloat(done) / CGFloat(total)))
                }
            }
            .frame(height: 9)

            HStack {
                Text(finished ? "明天见，辛苦啦" : "点「去签到」一键直达签到页")
                    .font(.caption2).foregroundColor(AppTheme.ink2)
                Spacer()
                Button { startRelay() } label: {
                    Label("接力签到", systemImage: "play.fill")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.accent)
                .clipShape(Capsule())
                .disabled(store.remaining == 0)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.radius)
                .fill(finished ? AnyShapeStyle(AppTheme.doneCard) : AnyShapeStyle(AppTheme.glassFill))
                .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.glassBorder, lineWidth: 1.2))
                .shadow(color: Color(hex: "9AA8BC").opacity(0.22), radius: 10, x: 0, y: 5)
        )
    }

    // MARK: 我的签到清单
    private var listSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Text("我的签到").font(.system(size: 18, weight: .bold)).foregroundColor(AppTheme.ink)
                Spacer()
                // 分享
                if #available(iOS 16.0, *) {
                    ShareLink(item: shareText) {
                        Text("分享").font(.caption2.weight(.semibold))
                            .foregroundColor(AppTheme.ink)
                            .padding(.horizontal, 12).padding(.vertical, 7)
                            .background(AppTheme.glassFill, in: Capsule())
                            .overlay(Capsule().stroke(AppTheme.glassBorder, lineWidth: 1))
                    }
                }
                // + 添加 App
                Button { showManage = true } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "plus").font(.system(size: 12, weight: .bold))
                        Text("添加 App").font(.caption2.weight(.semibold))
                    }
                    .foregroundColor(AppTheme.ink)
                    .padding(.horizontal, 12).padding(.vertical, 7)
                    .background(AppTheme.glassFill, in: Capsule())
                    .overlay(Capsule().stroke(AppTheme.glassBorder, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }

            // 分组标题
            if !selected.isEmpty {
                HStack {
                    Text("▾ 今日已签 (\(store.signedCount))")
                        .font(.caption.weight(.semibold)).foregroundColor(AppTheme.ink2)
                    Spacer()
                    Text("已自动折叠，点击可展开").font(.caption2).foregroundColor(AppTheme.ink2)
                }
                .padding(.horizontal, 4)
            }

            if selected.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "square.grid.2x2.fill").font(.system(size: 30))
                        .foregroundColor(AppTheme.accent)
                    Text("清单还是空的").font(.subheadline.weight(.semibold))
                    Text("点右上「添加 App」加入常用平台")
                        .font(.caption).foregroundColor(AppTheme.ink2)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 36)
                .background(cardBackground)
            } else {
                VStack(spacing: 10) {
                    // 用下标做 id：杜绝历史脏数据重复 id 导致 ForEach 崩溃。
                    ForEach(Array(sortedSelected.enumerated()), id: \.offset) { _, p in
                        todayRow(p)
                    }
                }
            }
        }
    }

    private var shareText: String {
        var lines = ["我的签到清单（轻松签到）"]
        for p in selected {
            lines.append("\(store.isSigned(p.id) ? "✓" : "○") \(p.name) — \(SignGuide.guide(for: p))")
        }
        return lines.joined(separator: "\n")
    }

    // MARK: 清单行（跳转 + 手动确认，不自动打勾）
    private func todayRow(_ p: SignPlatform) -> some View {
        let signed = store.isSigned(p.id)
        return HStack(spacing: 10) {
            PlatformIconView(platform: p, size: 42)

            VStack(alignment: .leading, spacing: 3) {
                Text(p.name).font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.ink)
                Text(SignGuide.guide(for: p)).font(.caption2).foregroundColor(AppTheme.ink2)
                    .lineLimit(2)
            }
            Spacer(minLength: 2)

            // 手动确认圈：真正签到完成后由用户点一下，不再点跳转就自动打勾
            Button { _ = markSigned(p.id) } label: {
                Image(systemName: signed ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(signed ? AppTheme.done : AppTheme.ink2)
            }
            .buttonStyle(.plain)
            .frame(width: 26, height: 26)
            .contentShape(Rectangle())

            // 跳转胶囊：直达型一键唤起；指路型先弹精确路径卡
            Text(SignGuide.isDirect(p) ? "去签到" : "看路径")
                .font(.caption2.weight(.semibold))
                .foregroundColor(AppTheme.accent)
                .padding(.horizontal, 12).padding(.vertical, 7)
                .background(AppTheme.accentSoft, in: Capsule())
                .contentShape(Capsule())
                .onTapGesture {
                    if SignGuide.isDirect(p) {
                        SignServices.openApp(p)
                        feedback("已直达\(p.name)签到页，签好点左边 ✓ 确认")
                    } else {
                        guidePlatform = p
                    }
                }
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
        .background(cardBackground)
        .opacity(signed ? 0.72 : 1)
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: AppTheme.radius)
            .fill(AppTheme.glassFill)
            .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.glassBorder, lineWidth: 1.2))
            .shadow(color: Color(hex: "9AA8BC").opacity(0.2), radius: 8, x: 0, y: 4)
    }

    // MARK: 接力浮层
    private var relayBar: some View {
        VStack(spacing: 10) {
            HStack {
                Text("接力签到 · 第 \(relayIndex + 1)/\(relayQueue.count) 个")
                    .font(.caption.weight(.semibold)).foregroundColor(AppTheme.ink2)
                Spacer()
                Button { relayActive = false } label: {
                    Image(systemName: "xmark.circle.fill").foregroundColor(AppTheme.ink2)
                }
            }
            if relayIndex < relayQueue.count,
               let p = store.platform(id: relayQueue[relayIndex]) {
                HStack(spacing: 10) {
                    PlatformIconView(platform: p, size: 34)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(p.name).font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.ink)
                        Text(SignGuide.guide(for: p)).font(.caption2).foregroundColor(AppTheme.ink2)
                            .lineLimit(2)
                    }
                    Spacer()
                }
            }
            HStack(spacing: 10) {
                Button { advanceRelay(mark: false) } label: {
                    Text("跳过").font(.caption.weight(.semibold))
                }.buttonStyle(.bordered).tint(AppTheme.accent)
                Spacer()
                Button { advanceRelay(mark: true) } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark")
                        Text("已签，下一个").font(.caption.weight(.semibold))
                    }
                }
                .buttonStyle(.borderedProminent).tint(AppTheme.accent)
                .clipShape(Capsule())
            }
        }
        .padding(14)
        .background(AppTheme.glassFill, in: RoundedRectangle(cornerRadius: AppTheme.radius))
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.glassBorder, lineWidth: 1.2))
        .shadow(color: Color(hex: "9AA8BC").opacity(0.3), radius: 12, x: 0, y: 6)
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
