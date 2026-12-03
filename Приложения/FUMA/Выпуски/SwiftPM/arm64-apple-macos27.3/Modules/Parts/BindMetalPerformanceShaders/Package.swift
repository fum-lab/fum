// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindMetalPerformanceShaders", platforms: [.macOS("27.3")],
    products: [.library(name: "BindMetalPerformanceShaders", targets: ["BindMetalPerformanceShaders"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindMetalPerformanceShaders", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
