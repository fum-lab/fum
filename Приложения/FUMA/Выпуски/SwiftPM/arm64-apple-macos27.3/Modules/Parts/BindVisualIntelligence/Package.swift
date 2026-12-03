// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindVisualIntelligence", platforms: [.macOS("27.3")],
    products: [.library(name: "BindVisualIntelligence", targets: ["BindVisualIntelligence"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindVisualIntelligence", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
