// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSpeech", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSpeech", targets: ["BindSpeech"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSpeech", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
