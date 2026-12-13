import Foundation
import GnoixPluginKit

/// 宿主通过 NSClassFromString("GnoixSignInPlugin") 找到入口。
@objc(GnoixSignInPlugin)
public final class SignInPluginEntry: NSObject, GnoixPluginEntryPoint {

    @MainActor
    public static func register() {
        SignInModuleRegistrar.register()
    }
}
