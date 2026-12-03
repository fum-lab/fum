// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindIntents", platforms: [.macOS("27.3")],
    products: [.library(name: "BindIntents", targets: ["BindIntents"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindIntents", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
