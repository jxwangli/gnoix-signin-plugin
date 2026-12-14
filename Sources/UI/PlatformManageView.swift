import Foundation
import SwiftUI

/// 平台管理：编辑每个平台的跳转协议/网页地址、添加自定义平台、删除自定义平台
@MainActor
struct PlatformManageView: View {
    @ObservedObject var store: SignStore
    @Environment(\.dismiss) private var dismiss
    @State private var editing: SignPlatform?
    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(groupByCategory(store.uniquePlatforms)) { group in
                    Section {
                        ForEach(Array(group.platforms.enumerated()), id: \.offset) { _, p in
                            HStack(spacing: 12) {
                                PlatformIconView(platform: p, size: 30)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(p.name).font(.subheadline.weight(.semibold))
                                    Text(p.desc).font(.caption2).foregroundColor(.secondary)
                                }
                                Spacer()
                                Button("编辑") { editing = p }
                                    .buttonStyle(.bordered).font(.caption)
                            }
                        }
                        .onDelete { idx in
                            for i in idx {
                                let p = group.platforms[i]
                                if p.isCustom { store.deletePlatform(p.id) }
                            }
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
            .navigationTitle("平台管理")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdd = true } label: { Image(systemName: "plus") }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("完成") { dismiss() }
                }
            }
            .sheet(item: $editing) { p in
                PlatformEditView(store: store, platform: p)
            }
            .sheet(isPresented: $showAdd) {
                PlatformEditView(store: store, platform: nil)
            }
        }
    }
}

/// 编辑 / 新增平台
@MainActor
struct PlatformEditView: View {
    @ObservedObject var store: SignStore
    let platform: SignPlatform?
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var emoji = "⭐"
    @State private var desc = ""
    @State private var scheme = ""
    @State private var web = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("基本信息") {
                    TextField("名称", text: $name)
                    TextField("图标 emoji", text: $emoji)
                    TextField("说明", text: $desc)
                }
                Section("跳转地址") {
                    TextField("App 协议（scheme://，可留空）", text: $scheme)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                    TextField("网页地址（https://）", text: $web)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                }
                Section {
                    Text("活动页常改版，跳转失效时来这里更新地址即可。App 协议与网页至少填一个。")
                        .font(.caption).foregroundColor(.secondary)
                }
            }
            .navigationTitle(platform == nil ? "添加平台" : "编辑平台")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("保存") { save(); dismiss() }
                }
            }
            .onAppear {
                if let p = platform {
                    name = p.name; emoji = p.emoji; desc = p.desc
                    scheme = p.scheme; web = p.web
                }
            }
        }
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else { return }
        if let origin = platform {
            var p = origin
            p.name = trimmedName; p.emoji = emoji.isEmpty ? "⭐" : emoji
            p.desc = desc; p.scheme = scheme; p.web = web
            // v1.1.26：手动改过链接的内置平台转为自定义，
            // 后续版本升级时内置数据覆盖逻辑会跳过它，保留用户自己的调整。
            if !origin.isCustom && (origin.scheme != scheme || origin.web != web) {
                p.isCustom = true
            }
            store.updatePlatform(p)
        } else {
            let p = SignPlatform(
                id: "c_\(Int(Date().timeIntervalSince1970))",
                name: trimmedName, emoji: emoji.isEmpty ? "⭐" : emoji,
                colorHex: "EEF1F5", scheme: scheme, web: web,
                desc: desc.isEmpty ? "自定义平台" : desc, isCustom: true
            )
            store.addPlatform(p)
        }
    }
}
