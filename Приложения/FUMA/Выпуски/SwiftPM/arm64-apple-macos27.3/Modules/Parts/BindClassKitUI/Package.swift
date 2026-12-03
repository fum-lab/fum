// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindClassKitUI", platforms: [.macOS("27.3")],
    products: [.library(name: "BindClassKitUI", targets: ["BindClassKitUI"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindClassKitUI", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
