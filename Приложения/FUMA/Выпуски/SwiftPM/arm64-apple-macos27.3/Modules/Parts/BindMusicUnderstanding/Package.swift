// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindMusicUnderstanding", platforms: [.macOS("27.3")],
    products: [.library(name: "BindMusicUnderstanding", targets: ["BindMusicUnderstanding"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindMusicUnderstanding", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
