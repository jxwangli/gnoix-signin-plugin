import Foundation
import SwiftUI
import GnoixPluginKit

/// 平台页签：对齐参考 App 风格——搜索框 + 横向分类 chips + 卡片式平台行。
/// 支持分类筛选、搜索、只看已选、展开/收起，避免 90+ 平台一次铺开太长。
@MainActor
struct PlatformListView: View {
    @ObservedObject var store: SignStore
    let theme: GnoixThemeProviding

    @State private var showManage = false
    @State private var searchText = ""
    @State private var filter: Filter = .all
    @State private var expanded: Set<String> = []

    private enum Filter: String, CaseIterable { case all = "全部", selected = "已选" }

    private var allGroups: [PlatformGroup] { groupByCategory(store.state.platforms) }

    private var groups: [PlatformGroup] {
        allGroups.compactMap { g in
            let items = g.platforms.filter { p in
                if filter == .selected && !store.isSelected(p.id) { return false }
                if searchText.isEmpty { return true }
                return p.name.localizedCaseInsensitiveContains(searchText)
                    || p.id.localizedCaseInsensitiveContains(searchText)
            }
            return items.isEmpty ? nil : PlatformGroup(category: g.category, platforms: items)
        }
    }

    private var searching: Bool { !searchText.trimmingCharacters(in: .whitespaces).isEmpty }

    private var allExpanded: Bool {
        !groups.isEmpty && groups.allSatisfy { searching || expanded.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView {
                    VStack(spacing: 14) {
                        // 搜索框
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass").foregroundColor(AppTheme.ink2)
                            TextField("搜索 App 名称", text: $searchText)
                                .font(.subheadline).foregroundColor(AppTheme.ink)
                        }
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppTheme.stroke, lineWidth: 1))

                        // 分类 chips
                        if !searching {
                            chipRow
                        }

                        // 平台分组
                        ForEach(groups) { group in
                            groupCard(group)
                        }

                        // 底部申请支持卡
                        applyCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
                .background(AppTheme.bg.ignoresSafeArea())
            }
            .navigationTitle("平台")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppTheme.bg, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 14) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                expanded = allExpanded ? [] : Set(groups.map { $0.id })
                            }
                        } label: {
                            Image(systemName: allExpanded ? "chevron.up" : "chevron.down")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        Button { showManage = true } label: {
                            Image(systemName: "square.and.pencil")
                        }
                    }
                    .foregroundColor(AppTheme.accent)
                }
            }
            .sheet(isPresented: $showManage) {
                PlatformManageView(store: store)
            }
        }
    }

    // MARK: 分类 chips（横向滚动）
    private var chipRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(Filter.allCases, id: \.self) { f in
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) { filter = f }
                    } label: {
                        Text(f == .all ? "全部" : "已选 \(store.selectedPlatforms.count)")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 14).padding(.vertical, 7)
                            .background(filter == f ? AppTheme.ink : AppTheme.card, in: Capsule())
                            .foregroundColor(filter == f ? .white : AppTheme.ink2)
                            .overlay(Capsule().stroke(AppTheme.stroke, lineWidth: filter == f ? 0 : 1))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: 分类卡片（可折叠）
    private func groupCard(_ group: PlatformGroup) -> some View {
        let isOpen = searching || expanded.contains(group.id)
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
                    Text("\(group.platforms.count)")
                        .font(.caption2.weight(.semibold)).foregroundColor(AppTheme.ink2)
                        .padding(.horizontal, 8).padding(.vertical, 2)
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
                    ForEach(group.platforms) { p in
                        platformRow(p)
                        if p.id != group.platforms.last?.id {
                            Divider().background(AppTheme.stroke).padding(.leading, 62)
                        }
                    }
                }
            }
        }
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: AppTheme.radius))
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.stroke, lineWidth: 1))
    }

    // MARK: 平台行
    private func platformRow(_ p: SignPlatform) -> some View {
        let on = store.isSelected(p.id)
        return HStack(spacing: 12) {
            PlatformIconView(platform: p, size: 38)
            VStack(alignment: .leading, spacing: 3) {
                Text(p.name).font(.subheadline).foregroundColor(AppTheme.ink)
                Text(p.desc).font(.caption2).foregroundColor(AppTheme.ink2).lineLimit(1)
            }
            Spacer(minLength: 4)
            if on {
                HStack(spacing: 3) {
                    Image(systemName: "checkmark")
                    Text("已添加")
                }
                .font(.caption2.weight(.semibold)).foregroundColor(AppTheme.done)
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

    // MARK: 底部申请支持卡
    private var applyCard: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text("找不到常签的 App？").font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.ink)
                Text("可在「平台管理」里添加自定义入口")
                    .font(.caption2).foregroundColor(AppTheme.ink2)
            }
            Spacer()
            Button { showManage = true } label: {
                Text("去添加").font(.caption2.weight(.semibold))
            }
            .buttonStyle(.bordered).tint(AppTheme.accent)
            .clipShape(Capsule())
        }
        .padding(14)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: AppTheme.radius))
        .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.stroke, lineWidth: 1))
    }
}
