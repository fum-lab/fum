// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCoreHaptics", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCoreHaptics", targets: ["BindCoreHaptics"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCoreHaptics", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
