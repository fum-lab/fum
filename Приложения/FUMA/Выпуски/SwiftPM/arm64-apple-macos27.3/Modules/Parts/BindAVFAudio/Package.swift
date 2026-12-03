// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindAVFAudio", platforms: [.macOS("27.3")],
    products: [.library(name: "BindAVFAudio", targets: ["BindAVFAudio"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindAVFAudio", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
