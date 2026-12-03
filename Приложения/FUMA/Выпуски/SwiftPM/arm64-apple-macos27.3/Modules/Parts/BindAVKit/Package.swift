// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindAVKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindAVKit", targets: ["BindAVKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindAVKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
