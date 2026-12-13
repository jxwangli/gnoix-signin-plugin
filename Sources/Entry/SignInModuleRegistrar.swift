import Foundation
import SwiftUI
import GnoixPluginKit

/// 签到模块自注册器。注册顺序 90：排在听书(45)之后，避免抢占主 Tab 位置。
@MainActor
public enum SignInModuleRegistrar {

    public static func register() {
        guard !ModuleRegistry.shared.contains(id: SignInModule.moduleID) else { return }

        let module = SignInModule()
        ModuleRegistry.shared.register(
            RegisteredModule(
                descriptor: SignInModule.descriptor,
                capabilities: SignInModule.capabilities,
                makeModule: { module }
            )
        )
    }
}
