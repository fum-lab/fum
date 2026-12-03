// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSensitiveContentAnalysis", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSensitiveContentAnalysis", targets: ["BindSensitiveContentAnalysis"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSensitiveContentAnalysis", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
