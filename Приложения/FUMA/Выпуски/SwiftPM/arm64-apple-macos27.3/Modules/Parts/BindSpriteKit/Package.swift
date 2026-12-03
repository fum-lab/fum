// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSpriteKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSpriteKit", targets: ["BindSpriteKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSpriteKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
