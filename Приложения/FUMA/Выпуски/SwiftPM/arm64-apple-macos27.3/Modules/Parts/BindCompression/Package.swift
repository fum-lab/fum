// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCompression", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCompression", targets: ["BindCompression"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCompression", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
