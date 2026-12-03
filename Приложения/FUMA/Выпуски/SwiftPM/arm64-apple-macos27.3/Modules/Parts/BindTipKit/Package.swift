// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindTipKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindTipKit", targets: ["BindTipKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindTipKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
