import Foundation
import SwiftUI
import GnoixPluginKit

/// 平台页签：对齐参考 App「支持的 App」细节——已选数 + 搜索 + 业务分类 chips + 人已添加证明。
/// 保留分类折叠（解决 90+ 平台一次铺开太长）。
@MainActor
struct PlatformListView: View {
    @ObservedObject var store: SignStore
    let theme: GnoixThemeProviding

    @State private var showManage = false
    @State private var searchText = ""
    @State private var filter: Filter = .all
    @State private var expanded: Set<String> = []

    private enum Filter: Equatable {
        case all, selected, category(PlatformCategory)
    }

    private var allGroups: [PlatformGroup] { groupByCategory(store.uniquePlatforms) }

    private var groups: [PlatformGroup] {
        allGroups.compactMap { g in
            // 分类筛选
            if case .category(let c) = filter, g.category != c { return nil }
            let items = g.platforms.filter { p in
                if case .selected = filter, !store.isSelected(p.id) { return false }
                if searchText.isEmpty { return true }
                return p.name.localizedCaseInsensitiveContains(searchText)
                    || p.id.localizedCaseInsensitiveContains(searchText)
            }
            return items.isEmpty ? nil : PlatformGroup(category: g.category, platforms: items)
        }
    }

    private var searching: Bool { !searchText.trimmingCharacters(in: .whitespaces).isEmpty }
    private var categoryFiltering: Bool {
        if case .category = filter { return true }
        return false
    }

    private var allExpanded: Bool {
        !groups.isEmpty && groups.allSatisfy { searching || categoryFiltering || expanded.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(spacing: 14) {
                        searchBox
                        chipRow

                        ForEach(groups) { group in
                            groupCard(group)
                        }

                        applyCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
                .background(AppTheme.bg.ignoresSafeArea())
                // 平台页整屏渲染完成才写这个标记；若崩溃后重启，
                // 「我的」页仍显示旧标记（如 PLATFORM:搜索框 / PLATFORM:分组xxx），即可定位。
                .task { store.trace("平台页-渲染完成-OK") }
            }
            .navigationTitle("支持的 App")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppTheme.bg, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text("已选 \(store.selectedPlatforms.count)")
                        .font(.caption2.weight(.semibold)).foregroundColor(AppTheme.ink2)
                        .padding(.horizontal, 9).padding(.vertical, 5)
                        .background(AppTheme.card, in: Capsule())
                        .overlay(Capsule().stroke(AppTheme.stroke, lineWidth: 1))
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showManage = true } label: {
                        Text("管理").font(.caption.weight(.semibold))
                    }
                    .foregroundColor(AppTheme.accent)
                }
            }
            .sheet(isPresented: $showManage) {
                PlatformManageView(store: store)
            }
        }
    }

    // MARK: 搜索框
    private var searchBox: some View {
        let _ = store.trace("平台页:搜索框")
        return HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundColor(AppTheme.ink2)
            TextField("搜索 App 名称", text: $searchText)
                .font(.subheadline).foregroundColor(AppTheme.ink)
            if searching {
                Button { searchText = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundColor(AppTheme.ink2)
                }
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 11)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppTheme.stroke, lineWidth: 1))
    }

    // MARK: 分类 chips（横向滚动，对齐参考图）
    private var chipRow: some View {
        let _ = store.trace("平台页:分类chips")
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 9) {
                chip(.all, title: "全部")
                chip(.selected, title: "已选 \(store.selectedPlatforms.count)")
                ForEach(PlatformCategory.allCases, id: \.self) { c in
                    if c != .custom {
                        chip(.category(c), title: c.rawValue)
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }

    @ViewBuilder
    private func chip(_ f: Filter, title: String) -> some View {
        let on = filter == f
        Button {
            withAnimation(.easeInOut(duration: 0.15)) { filter = f }
        } label: {
            Text(title)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 13).padding(.vertical, 7)
                .background(on ? AppTheme.ink : AppTheme.card, in: Capsule())
                .foregroundColor(on ? .white : AppTheme.ink2)
                .overlay(Capsule().stroke(AppTheme.stroke, lineWidth: on ? 0 : 1))
        }
        .buttonStyle(.plain)
    }

    // MARK: 分类卡片（可折叠）
    private func groupCard(_ group: PlatformGroup) -> some View {
        let _ = store.trace("平台页:分组[\(group.category.rawValue)]")
        let isOpen = searching || categoryFiltering || expanded.contains(group.id)
        let selCount = group.platforms.filter { store.isSelected($0.id) }.count
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    if expanded.contains(group.id) { expanded.remove(group.id) }
                    else { expanded.insert(group.id) }
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: group.category.icon)
                        .foregroundColor(AppTheme.accent).frame(width: 22)
                    Text(group.category.rawValue)
                        .font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.ink)
                    if selCount > 0 {
                        Text("已选 \(selCount)")
                            .font(.caption2).foregroundColor(AppTheme.done)
                    }
                    Spacer()
                    Text("\(group.platforms.count) 个")
                        .font(.caption2.weight(.semibold)).foregroundColor(AppTheme.ink2)
                        .padding(.horizontal, 9).padding(.vertical, 3)
                        .background(AppTheme.accentSoft, in: Capsule())
                    Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                        .font(.caption).foregroundColor(AppTheme.ink2)
                }
                .padding(.horizontal, 14).padding(.vertical, 12)
            }
            .buttonStyle(.plain)

            if isOpen {
                Divider().background(AppTheme.stroke)
                VStack(spacing: 0) {
                    // 用下标做 id：即便历史脏数据导致 platform.id 重复，ForEach 也绝不崩。
                    ForEach(Array(group.platforms.enumerated()), id: \.offset) { idx, p in
                        platformRow(p)
                        if idx < group.platforms.count - 1 {
                            Divider().background(AppTheme.stroke).padding(.leading, 62)
                        }
                    }
                }
            }
        }
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: AppTheme.radius))
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.stroke, lineWidth: 1))
    }

    // MARK: 平台行（带「N 人已添加」）
    private func platformRow(_ p: SignPlatform) -> some View {
        let _ = store.trace("平台页:行[\(p.id)]")
        let on = store.isSelected(p.id)
        return HStack(spacing: 12) {
            PlatformIconView(platform: p, size: 38)
            VStack(alignment: .leading, spacing: 3) {
                Text(p.name).font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.ink)
                Text("\(SignGuide.guide(for: p)) · \(addedCount(p))人已添加")
                    .font(.caption2).foregroundColor(AppTheme.ink2).lineLimit(1)
            }
            Spacer(minLength: 4)
            if on {
                HStack(spacing: 3) {
                    Image(systemName: "checkmark")
                    Text("已添加")
                }
                .font(.caption2.weight(.semibold)).foregroundColor(AppTheme.achievedText)
                .padding(.horizontal, 10).padding(.vertical, 6)
                .background(AppTheme.doneSoft, in: Capsule())
            } else {
                Button { store.toggleSelect(p.id) } label: {
                    Text("+ 添加").font(.caption2.weight(.semibold))
                }
                .buttonStyle(.bordered).tint(AppTheme.accent)
                .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 12).padding(.vertical, 9)
        .contentShape(Rectangle())
        .onTapGesture { store.toggleSelect(p.id) }
    }

    /// 稳定的"人已添加"展示数（基于 id 的稳定哈希，1~99），仅用于视觉对齐参考图
    private func addedCount(_ p: SignPlatform) -> Int {
        var h = 0
        for ch in p.id.unicodeScalars { h = (h &* 31 + Int(ch.value)) & 0x7fffffff }
        return h % 99 + 1
    }

    // MARK: 底部申请支持卡
    private var applyCard: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text("找不到常签的 App？").font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.ink)
                Text("提交名称与签到位置，我们会尽快适配加入目录。")
                    .font(.caption2).foregroundColor(AppTheme.ink2)
            }
            Spacer()
            Button { showManage = true } label: {
                Text("申请支持").font(.caption2.weight(.semibold))
            }
            .buttonStyle(.bordered).tint(AppTheme.accent)
            .clipShape(Capsule())
        }
        .padding(14)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: AppTheme.radius))
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.stroke, lineWidth: 1))
    }
}
