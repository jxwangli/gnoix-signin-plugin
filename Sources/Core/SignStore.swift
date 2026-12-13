import Foundation
import GnoixPluginKit

/// 签到状态存储：基于宿主注入的 preferences，JSON 序列化整个 state。
/// 宿主用的是同一份单例偏好，重启后仍在，实现本地持久化。
@MainActor
final class SignStore: ObservableObject {
    private let prefs: GnoixPreferencesProviding
    private let prefKey = "signin.state.v1"
    private let crumbKey = "signin.crumb.v1"

    @Published var state: SignState

    /// 启动时读到的「上次运行最后一步」标记（崩溃诊断用）。
    /// 正常退出会停在 APP_READY；若停在 PLATFORM_* 说明上次崩在平台页渲染。
    let diagnosticStage: String

    init(context: GnoixModuleContext) {
        self.prefs = context.preferences
        self.diagnosticStage = prefs.string(forKey: crumbKey) ?? "（无记录）"
        prefs.set("APP_LAUNCH", forKey: crumbKey)
        if let raw = prefs.string(forKey: prefKey),
           let data = raw.data(using: .utf8),
           var decoded = try? JSONDecoder().decode(SignState.self, from: data) {
            // 跨天重置已签列表
            if decoded.date != BuiltinPlatforms.todayString() {
                decoded.date = BuiltinPlatforms.todayString()
                decoded.signed = []
            }
            // v1.1.26 关键修复「改了链接不下发」：
            // 旧升级逻辑只补缺失 id、已存在 id 一律不更新，导致老用户本地一直停留在
            // 早期首页 scheme（如 taobao://），内置修复过的直达链接从未真正下发。
            // 现在用最新内置数据覆盖所有「非自定义」平台的展示与链接字段；
            // 用户在编辑页手动改过链接的平台会被标记 isCustom=true，此处不动；
            // 选中/已签状态保持原样，不影响签到进度。
            for i in decoded.platforms.indices where !decoded.platforms[i].isCustom {
                if let b = BuiltinPlatforms.all.first(where: { $0.id == decoded.platforms[i].id }) {
                    decoded.platforms[i].name = b.name
                    decoded.platforms[i].emoji = b.emoji
                    decoded.platforms[i].colorHex = b.colorHex
                    decoded.platforms[i].scheme = b.scheme
                    decoded.platforms[i].web = b.web
                    decoded.platforms[i].desc = b.desc
                }
            }
            // 版本升级对齐内置库：
            // 1) 补齐新增的内置平台
            for b in BuiltinPlatforms.all where !decoded.platforms.contains(where: { $0.id == b.id }) {
                decoded.platforms.append(b)
            }
            // 2) 移除已下架的内置平台（非自定义、且不在最新内置库中），
            //    同时从选中/已签中清掉，避免"假签到"残留
            let builtinIDs = Set(BuiltinPlatforms.all.map { $0.id })
            let obsolete = decoded.platforms.filter { !$0.isCustom && !builtinIDs.contains($0.id) }.map { $0.id }
            if !obsolete.isEmpty {
                let dead = Set(obsolete)
                decoded.platforms.removeAll { dead.contains($0.id) }
                decoded.selected.removeAll { dead.contains($0) }
                decoded.signed.removeAll { dead.contains($0) }
            }
            // v1.1.23 修复「打开即闪退」：
            // 用户从 100+/114 平台版本多次升降级到 30 平台，本地持久化 JSON 可能
            // 残留重复 id 或已失效 id。SwiftUI 的 ForEach 遇到重复 id 会在视图构建时
            // 直接抛运行时异常（The ID was used more than once），表现为插件加载成功、
            // 一点开就闪退。这里做有序去重 + 有效性校验，兜住所有脏数据。
            var seenIDs = Set<String>()
            decoded.platforms = decoded.platforms.filter { seenIDs.insert($0.id).inserted }
            let validIDs = Set(decoded.platforms.map { $0.id })
            func orderedUnique(_ arr: [String]) -> [String] {
                var s = Set<String>()
                return arr.filter { validIDs.contains($0) && s.insert($0).inserted }
            }
            decoded.selected = orderedUnique(decoded.selected)
            decoded.signed = orderedUnique(decoded.signed)
            self.state = decoded
        } else {
            self.state = SignState(
                date: BuiltinPlatforms.todayString(),
                signed: [],
                selected: BuiltinPlatforms.defaultSelected,
                platforms: BuiltinPlatforms.all
            )
        }
        persist()
    }

    func persist() {
        // 写盘前最后一道清洗：运行期也可能因 addPlatform 等产生重复 id，
        // 一次性洗掉并同步 selected/signed，避免下次读取时再触发 ForEach 崩溃。
        var seen = Set<String>()
        let unique = state.platforms.filter { seen.insert($0.id).inserted }
        if unique.count != state.platforms.count {
            state.platforms = unique
            let valid = Set(unique.map { $0.id })
            state.selected = state.selected.filter { valid.contains($0) }
            state.signed = state.signed.filter { valid.contains($0) }
        }
        guard let data = try? JSONEncoder().encode(state),
              let raw = String(data: data, encoding: .utf8) else { return }
        prefs.set(raw, forKey: prefKey)
    }

    /// 记录当前运行到哪一步（同步写盘，崩溃前一刻的位置也会留下）。
    /// 用于定位平台页闪退：重启后「我的」页显示上次停留的阶段。
    func trace(_ stage: String) { prefs.set(stage, forKey: crumbKey) }

    // MARK: - 查询
    func platform(id: String) -> SignPlatform? { state.platforms.first { $0.id == id } }

    /// 全局唯一的平台列表。平台页/平台管理页的 ForEach 必须用这个，
    /// 而不是直接用 state.platforms——旧版本升降级可能残留重复 id，
    /// SwiftUI ForEach 遇到重复 id 会在视图构建时抛异常（打开平台页即闪退）。
    var uniquePlatforms: [SignPlatform] {
        var seen = Set<String>()
        return state.platforms.filter { seen.insert($0.id).inserted }
    }

    var selectedPlatforms: [SignPlatform] {
        // 双保险：即便 state.selected 因旧数据含重复 id，也在这里去重，
        // 保证 ForEach(sortedSelected) 的 id 唯一，杜绝视图构建时崩溃。
        var seen = Set<String>()
        return state.selected.compactMap { platform(id: $0) }.filter { seen.insert($0.id).inserted }
    }
    var signedCount: Int { selectedPlatforms.filter { state.signed.contains($0.id) }.count }
    var remaining: Int { selectedPlatforms.count - signedCount }
    func isSigned(_ id: String) -> Bool { state.signed.contains(id) }
    func isSelected(_ id: String) -> Bool { state.selected.contains(id) }

    // MARK: - 变更
    func toggleSelect(_ id: String) {
        if let i = state.selected.firstIndex(of: id) {
            state.selected.remove(at: i)
            state.signed.removeAll { $0 == id }
        } else {
            state.selected.append(id)
        }
        persist()
    }

    func toggleSigned(_ id: String) {
        if let i = state.signed.firstIndex(of: id) { state.signed.remove(at: i) }
        else { state.signed.append(id) }
        persist()
    }

    func markSigned(_ id: String) {
        if !state.signed.contains(id) { state.signed.append(id); persist() }
    }

    func addPlatform(_ p: SignPlatform) {
        state.platforms.append(p)
        if !state.selected.contains(p.id) { state.selected.append(p.id) }
        persist()
    }

    func updatePlatform(_ p: SignPlatform) {
        if let i = state.platforms.firstIndex(where: { $0.id == p.id }) {
            state.platforms[i] = p
            persist()
        }
    }

    func deletePlatform(_ id: String) {
        state.platforms.removeAll { $0.id == id }
        state.selected.removeAll { $0 == id }
        state.signed.removeAll { $0 == id }
        persist()
    }

    func updateRemind(time: String, enabled: Bool) {
        state.remindTime = time
        state.remindEnabled = enabled
        persist()
    }

    func updateCloudURL(_ url: String) { state.cloudURL = url; persist() }

    /// 从云端 JSON（数组，按 id 覆盖 scheme/web）更新链接
    func applyCloudLinks(_ arr: [[String: String]]) {
        for item in arr {
            guard let id = item["id"], let i = state.platforms.firstIndex(where: { $0.id == id }) else { continue }
            if let s = item["scheme"] { state.platforms[i].scheme = s }
            if let w = item["web"] { state.platforms[i].web = w }
        }
        persist()
    }

    /// 每天首次进入时检查跨天重置
    func ensureToday() {
        let t = BuiltinPlatforms.todayString()
        if state.date != t {
            state.date = t
            state.signed = []
            persist()
        }
    }
}
