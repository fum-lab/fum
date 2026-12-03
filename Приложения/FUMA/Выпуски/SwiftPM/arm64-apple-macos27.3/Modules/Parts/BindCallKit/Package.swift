// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCallKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCallKit", targets: ["BindCallKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCallKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
