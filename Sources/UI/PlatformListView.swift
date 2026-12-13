import Foundation
import SwiftUI
import GnoixPluginKit

/// 平台页签：按分类折叠展示，默认收起，避免 90+ 平台一次铺开太长。
/// 支持搜索、只看已选、展开/收起全部分类。
@MainActor
struct PlatformListView: View {
    @ObservedObject var store: SignStore
    let theme: GnoixThemeProviding

    @State private var showManage = false
    @State private var searchText = ""
    @State private var onlySelected = false
    /// 展开的分类 id 集合；默认全收起
    @State private var expanded: Set<String> = []

    private var groups: [PlatformGroup] {
        groupByCategory(store.state.platforms).compactMap { g in
            let items = g.platforms.filter { p in
                if onlySelected && !store.isSelected(p.id) { return false }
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
            List {
                if !searching {
                    Section {
                        HStack(spacing: 12) {
                            Picker("筛选", selection: $onlySelected) {
                                Text("全部").tag(false)
                                Text("已选 \(store.selectedPlatforms.count)").tag(true)
                            }
                            .pickerStyle(.segmented)
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    if allExpanded {
                                        expanded.removeAll()
                                    } else {
                                        expanded = Set(groups.map { $0.id })
                                    }
                                }
                            } label: {
                                Image(systemName: allExpanded ? "chevron.up" : "chevron.down")
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .buttonStyle(.bordered)
                            .frame(width: 40)
                            .accessibilityLabel(allExpanded ? "全部收起" : "全部展开")
                        }
                    }
                }

                ForEach(groups) { group in
                    Section {
                        DisclosureGroup(isExpanded: expandBinding(for: group.id)) {
                            ForEach(group.platforms) { p in
                                platformRow(p)
                            }
                        } label: {
                            categoryHeader(group)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("平台")
            .searchable(text: $searchText, prompt: "搜索平台名称")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showManage = true } label: {
                        Image(systemName: "square.and.pencil")
                    }
                }
            }
            .sheet(isPresented: $showManage) {
                PlatformManageView(store: store)
            }
        }
    }

    @ViewBuilder
    private func categoryHeader(_ group: PlatformGroup) -> some View {
        let selectedCount = group.platforms.filter { store.isSelected($0.id) }.count
        HStack(spacing: 10) {
            Image(systemName: group.category.icon)
                .foregroundColor(theme.accentColor)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 1) {
                Text(group.category.rawValue).font(.subheadline.weight(.semibold))
                if selectedCount > 0 {
                    Text("已选 \(selectedCount) 个").font(.caption2).foregroundColor(.secondary)
                }
            }
            Spacer()
            Text("\(group.platforms.count)")
                .font(.caption).foregroundColor(.secondary)
                .padding(.horizontal, 8).padding(.vertical, 2)
                .background(Color.secondary.opacity(0.12), in: Capsule())
        }
    }

    private func expandBinding(for id: String) -> Binding<Bool> {
        Binding(
            get: { searching || expanded.contains(id) },
            set: { newValue in
                if newValue { expanded.insert(id) } else { expanded.remove(id) }
            }
        )
    }

    private func platformRow(_ p: SignPlatform) -> some View {
        let on = store.isSelected(p.id)
        return HStack(spacing: 12) {
            PlatformIconView(platform: p, size: 30)
            VStack(alignment: .leading, spacing: 1) {
                Text(p.name).font(.subheadline)
                if on {
                    Text(p.desc).font(.caption2).foregroundColor(.secondary)
                }
            }
            Spacer()
            Button {
                store.toggleSelect(p.id)
            } label: {
                Image(systemName: on ? "checkmark.circle.fill" : "plus.circle")
                    .foregroundColor(on ? theme.accentColor : .secondary)
                    .font(.title3)
            }.buttonStyle(.plain)
        }
        .contentShape(Rectangle())
        .onTapGesture { store.toggleSelect(p.id) }
    }
}
