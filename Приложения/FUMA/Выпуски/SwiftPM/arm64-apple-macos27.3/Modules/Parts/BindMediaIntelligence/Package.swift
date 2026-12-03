// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindMediaIntelligence", platforms: [.macOS("27.3")],
    products: [.library(name: "BindMediaIntelligence", targets: ["BindMediaIntelligence"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindMediaIntelligence", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
