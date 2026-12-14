import Foundation
import SwiftUI
import GnoixPluginKit

/// 签到清单模块。作为宿主的一个独立 Tab 存在。
@MainActor
public final class SignInModule: GnoixModule {

    public static let moduleID = "signin"

    public static var descriptor: GnoixModuleDescriptor {
        GnoixModuleDescriptor(
            id: moduleID,
            title: "签到",
            iconSystemName: "checkmark.circle",
            order: 90,
            version: "1.1.39"
        )
    }

    public static var capabilities: Set<GnoixCapability> { [] }

    /// store 依赖 context.preferences，只能在 makeRootView 拿到 context 后构造，这里缓存复用。
    private var store: SignStore?

    private func store(for context: GnoixModuleContext) -> SignStore {
        if let store = store { return store }
        let s = SignStore(context: context)
        self.store = s
        return s
    }

    public func makeRootView(context: GnoixModuleContext) -> AnyView {
        let s = store(for: context)
        s.ensureToday()
        return AnyView(SignInTabView(store: s, theme: context.theme))
    }

    /// 设置已并入插件内的「我的」页签，不再占用宿主的全局设置页签。
    public func makeSettingsView(context: GnoixModuleContext) -> AnyView? {
        nil
    }

    public func moduleDidActivate() {
        store?.ensureToday()
    }
}
