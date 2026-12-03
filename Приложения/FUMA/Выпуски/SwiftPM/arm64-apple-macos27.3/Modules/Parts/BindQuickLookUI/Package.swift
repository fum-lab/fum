// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindQuickLookUI", platforms: [.macOS("27.3")],
    products: [.library(name: "BindQuickLookUI", targets: ["BindQuickLookUI"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindQuickLookUI", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
