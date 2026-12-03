// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindMetalPerformanceShadersGraph", platforms: [.macOS("27.3")],
    products: [.library(name: "BindMetalPerformanceShadersGraph", targets: ["BindMetalPerformanceShadersGraph"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindMetalPerformanceShadersGraph", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
