// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindRealityKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindRealityKit", targets: ["BindRealityKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindRealityKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
