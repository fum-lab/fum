// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindVision", platforms: [.macOS("27.3")],
    products: [.library(name: "BindVision", targets: ["BindVision"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindVision", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
