// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindGameplayKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindGameplayKit", targets: ["BindGameplayKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindGameplayKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
