// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindScriptingBridge", platforms: [.macOS("27.3")],
    products: [.library(name: "BindScriptingBridge", targets: ["BindScriptingBridge"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindScriptingBridge", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
