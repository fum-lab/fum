// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindAudioVideoBridging", platforms: [.macOS("27.3")],
    products: [.library(name: "BindAudioVideoBridging", targets: ["BindAudioVideoBridging"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindAudioVideoBridging", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
