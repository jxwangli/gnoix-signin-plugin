import Foundation
import SwiftUI
import GnoixPluginKit

/// 平台页（v1.1.37 保守重写）：
/// 旧版用「ScrollView + 自定义卡片 + 分类chips(ForEach(allCases)+if视图) + 折叠动画」，
/// 崩溃自诊断定位到卡在「分类chips」——SwiftUI 在宿主插件里对嵌套 ForEach + @ViewBuilder + if 视图敏感。
/// 本版改为最保守的系统 List + Section + 扁平行，ForEach 一律用数组下标做 id，
/// 去掉 chips 筛选 / 折叠动画 / 凑数卡片，只保留核心：搜索、图标、分类、添加/取消。
@MainActor
struct PlatformListView: View {
    @ObservedObject var store: SignStore
    let theme: GnoixThemeProviding

    @State private var searchText = ""

    /// 过滤后的平台（搜索为空时全部）
    private var platforms: [SignPlatform] {
        let list = store.uniquePlatforms
        if searchText.trimmingCharacters(in: .whitespaces).isEmpty { return list }
        return list.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
                || $0.id.localizedCaseInsensitiveContains(searchText)
        }
    }

    /// 分组（按分类顺序）
    private var groups: [PlatformGroup] {
        groupByCategory(platforms)
    }

    var body: some View {
        let _ = store.trace("平台页:body")
        return NavigationStack {
            List {
                Section {
                    TextField("搜索 App 名称", text: $searchText)
                        .font(.subheadline)
                } header: {
                    Text("已选 \(store.selectedPlatforms.count) 个 · 点行添加/取消")
                }

                ForEach(Array(groups.enumerated()), id: \.offset) { _, group in
                    Section {
                        ForEach(Array(group.platforms.enumerated()), id: \.offset) { _, p in
                            platformRow(p)
                        }
                    } header: {
                        Text(group.category.rawValue)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.bg)
            .navigationTitle("支持的 App")
            .navigationBarTitleDisplayMode(.inline)
            .tint(AppTheme.accent)
            // 整屏渲染完成才写这个标记；若崩溃后重启，「我的」页仍显示旧标记，可定位。
            .task { store.trace("平台页-渲染完成-OK") }
        }
    }

    /// 单个平台行（最保守写法：无自定义卡片、无动画、无 @ViewBuilder 函数）
    private func platformRow(_ p: SignPlatform) -> some View {
        let _ = store.trace("平台页:行[\(p.id)]")
        let on = store.isSelected(p.id)
        return HStack(spacing: 12) {
            PlatformIconView(platform: p, size: 34)
            VStack(alignment: .leading, spacing: 3) {
                Text(p.name).font(.subheadline.weight(.semibold)).foregroundColor(AppTheme.ink)
                Text(SignGuide.guide(for: p))
                    .font(.caption2).foregroundColor(AppTheme.ink2).lineLimit(1)
            }
            Spacer(minLength: 4)
            if on {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(AppTheme.done)
            } else {
                Image(systemName: "plus.circle")
                    .foregroundColor(AppTheme.accent)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { store.toggleSelect(p.id) }
    }
}
