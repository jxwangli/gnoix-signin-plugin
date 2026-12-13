import Foundation
import GnoixPluginKit

/// 签到状态存储：基于宿主注入的 preferences，JSON 序列化整个 state。
/// 宿主用的是同一份单例偏好，重启后仍在，实现本地持久化。
@MainActor
final class SignStore: ObservableObject {
    private let prefs: GnoixPreferencesProviding
    private let prefKey = "signin.state.v1"

    @Published var state: SignState

    init(context: GnoixModuleContext) {
        self.prefs = context.preferences
        if let raw = prefs.string(forKey: prefKey),
           let data = raw.data(using: .utf8),
           var decoded = try? JSONDecoder().decode(SignState.self, from: data) {
            // 跨天重置已签列表
            if decoded.date != BuiltinPlatforms.todayString() {
                decoded.date = BuiltinPlatforms.todayString()
                decoded.signed = []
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
        guard let data = try? JSONEncoder().encode(state),
              let raw = String(data: data, encoding: .utf8) else { return }
        prefs.set(raw, forKey: prefKey)
    }

    // MARK: - 查询
    func platform(id: String) -> SignPlatform? { state.platforms.first { $0.id == id } }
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
