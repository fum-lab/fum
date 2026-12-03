// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCoreAudioTypes", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCoreAudioTypes", targets: ["BindCoreAudioTypes"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCoreAudioTypes", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
