// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSceneKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSceneKit", targets: ["BindSceneKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSceneKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
