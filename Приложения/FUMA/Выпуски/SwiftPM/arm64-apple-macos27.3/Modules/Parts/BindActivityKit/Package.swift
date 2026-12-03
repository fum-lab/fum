// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindActivityKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindActivityKit", targets: ["BindActivityKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindActivityKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
