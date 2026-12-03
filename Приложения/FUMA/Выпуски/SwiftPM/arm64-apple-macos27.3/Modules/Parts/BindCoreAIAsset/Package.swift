// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCoreAIAsset", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCoreAIAsset", targets: ["BindCoreAIAsset"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCoreAIAsset", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
