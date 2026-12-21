import Foundation
import SwiftUI
import GnoixPluginKit

/// 平台页（v1.1.41 美化版）：
/// 恢复分类分组 + 官方图标 + 卡片列表，观感对齐主页「轻松签到」。
/// 安全约束（v1.1.38 闪退根治成果，务必保留）：
/// 1. 分类用纯函数 groupByCategory → PlatformCategory.of（纯 switch），
///    绝不引入 static let 字典/数组的懒初始化（idMap 静态懒初始化曾在动态库触发 SIGTRAP）。
/// 2. ForEach 一律用下标 offset 做 id，兜住历史脏数据的重复 id，杜绝视图构建崩溃。
/// 3. 配色用固定 AppTheme，不注入 colorScheme environment、不用宿主材质。
/// 4. 图标走 PlatformIconView（bundle 资源 + emoji 兜底），不依赖网络。
@MainActor
struct PlatformListView: View {
    @ObservedObject var store: SignStore
    let theme: GnoixThemeProviding

    @State private var showManage = false

    private var platforms: [SignPlatform] { store.uniquePlatforms }
    private var groups: [PlatformGroup] { groupByCategory(platforms) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                headerCard
                ForEach(groups) { group in
                    groupSection(group)
                }
            }
            .padding(16)
        }
        .background(GlassBackground())
        .sheet(isPresented: $showManage) {
            PlatformManageView(store: store)
        }
    }

    // MARK: 顶部说明卡
    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 9).fill(AppTheme.iconYellow)
                    Image(systemName: "square.grid.2x2.fill")
                        .font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                }
                .frame(width: 30, height: 30)
                Text("全部平台").font(.system(size: 17, weight: .bold))
                    .foregroundColor(AppTheme.ink)
                Spacer()
                Text("\(platforms.count) 个")
                    .font(.caption2.weight(.semibold)).foregroundColor(AppTheme.accent)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(AppTheme.accentSoft, in: Capsule())
                Button { showManage = true } label: {
                    Text("管理").font(.caption2.weight(.semibold))
                }
                .foregroundColor(AppTheme.accent)
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(AppTheme.glassFill, in: Capsule())
                .overlay(Capsule().stroke(AppTheme.glassBorder, lineWidth: 1))
            }
            Text("点平台可加入或移出「我的签到」；加入后到「签到」页一键直达签到入口。点「管理」可编辑跳转链接、添加或删除自定义平台。")

                .font(.caption).foregroundColor(AppTheme.ink2)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
    }

    // MARK: 单个分类分组
    private func groupSection(_ group: PlatformGroup) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 7) {
                Image(systemName: group.category.icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppTheme.accent)
                Text(group.category.rawValue)
                    .font(.system(size: 15, weight: .bold)).foregroundColor(AppTheme.ink)
                Text("\(group.platforms.count)")
                    .font(.caption2.weight(.semibold)).foregroundColor(AppTheme.ink2)
                Spacer()
            }
            .padding(.horizontal, 2)

            VStack(spacing: 8) {
                ForEach(Array(group.platforms.enumerated()), id: \.offset) { _, p in
                    platformRow(p)
                }
            }
        }
    }

    // MARK: 平台卡片行
    private func platformRow(_ p: SignPlatform) -> some View {
        let selected = store.isSelected(p.id)
        return HStack(spacing: 12) {
            PlatformIconView(platform: p, size: 38)

            VStack(alignment: .leading, spacing: 3) {
                Text(p.name).font(.subheadline.weight(.semibold))
                    .foregroundColor(AppTheme.ink)
                Text(p.desc).font(.caption2).foregroundColor(AppTheme.ink2)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)

            Image(systemName: selected ? "checkmark.circle.fill" : "plus.circle")
                .font(.system(size: 21))
                .foregroundColor(selected ? AppTheme.done : AppTheme.ink2)
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(selected ? AnyShapeStyle(AppTheme.doneCard) : AnyShapeStyle(AppTheme.glassFill))
                .overlay(RoundedRectangle(cornerRadius: 15).stroke(AppTheme.glassBorder, lineWidth: 1.2))
                .shadow(color: Color(hex: "9AA8BC").opacity(0.18), radius: 6, x: 0, y: 3)
        )
        .contentShape(Rectangle())
        .onTapGesture { store.toggleSelect(p.id) }
        .accessibilityLabel("\(p.name)，\(selected ? "已加入" : "未加入")")
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: AppTheme.radius)
            .fill(AppTheme.glassFill)
            .overlay(RoundedRectangle(cornerRadius: AppTheme.radius).stroke(AppTheme.glassBorder, lineWidth: 1.2))
            .shadow(color: Color(hex: "9AA8BC").opacity(0.2), radius: 8, x: 0, y: 4)
    }
}
