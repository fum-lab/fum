// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindAppleTextureEncoder", platforms: [.macOS("27.3")],
    products: [.library(name: "BindAppleTextureEncoder", targets: ["BindAppleTextureEncoder"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindAppleTextureEncoder", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
