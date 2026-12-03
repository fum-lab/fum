// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindAudioUnit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindAudioUnit", targets: ["BindAudioUnit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindAudioUnit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
