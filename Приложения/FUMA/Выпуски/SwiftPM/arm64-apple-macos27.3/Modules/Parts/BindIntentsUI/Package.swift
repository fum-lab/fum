// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindIntentsUI", platforms: [.macOS("27.3")],
    products: [.library(name: "BindIntentsUI", targets: ["BindIntentsUI"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindIntentsUI", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
