// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindLatentSemanticMapping", platforms: [.macOS("27.3")],
    products: [.library(name: "BindLatentSemanticMapping", targets: ["BindLatentSemanticMapping"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindLatentSemanticMapping", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
