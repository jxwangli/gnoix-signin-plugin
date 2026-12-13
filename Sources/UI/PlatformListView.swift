import Foundation
import SwiftUI
import GnoixPluginKit

/// 平台页签：按分类列出全部平台，勾选是否加入每日清单，并可编辑跳转地址。
@MainActor
struct PlatformListView: View {
    @ObservedObject var store: SignStore
    let theme: GnoixThemeProviding

    @State private var showManage = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 10) {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(theme.accentColor)
                        Text("勾选要每日签到的平台；点右上角可编辑跳转地址、添加自定义平台。")
                            .font(.caption).foregroundColor(.secondary)
                    }
                }

                ForEach(groupByCategory(store.state.platforms)) { group in
                    Section {
                        ForEach(group.platforms) { p in
                            platformRow(p)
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
            .navigationTitle("平台")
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

    private func platformRow(_ p: SignPlatform) -> some View {
        let on = store.isSelected(p.id)
        return HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8).fill(Color(hex: p.colorHex))
                Text(p.emoji).font(.system(size: 18))
            }.frame(width: 30, height: 30)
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
