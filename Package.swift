// swift-tools-version: 5.9
//
// 仅供独立语法检查：把 GnoixPluginKit 契约副本编进来，验证除宿主依赖外的代码可编译。
// 真正可导入 Gnoix 的插件由 ci/project.yml + GitHub Actions 链接宿主 framework 产出。
import PackageDescription

let package = Package(
    name: "SignInPlugin",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "SignInPlugin", targets: ["SignInPlugin"])
    ],
    targets: [
        .target(
            name: "SignInPlugin",
            dependencies: ["GnoixPluginKit"],
            path: "Sources",
            swiftSettings: [.unsafeFlags(["-enable-library-evolution"])]
        ),
        .target(name: "GnoixPluginKit", path: "PluginKitShim")
    ]
)
