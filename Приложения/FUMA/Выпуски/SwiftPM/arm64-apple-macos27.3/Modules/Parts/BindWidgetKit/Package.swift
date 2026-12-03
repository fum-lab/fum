// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindWidgetKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindWidgetKit", targets: ["BindWidgetKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindWidgetKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
