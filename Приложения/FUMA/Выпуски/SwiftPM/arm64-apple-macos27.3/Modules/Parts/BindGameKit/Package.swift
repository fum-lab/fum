// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindGameKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindGameKit", targets: ["BindGameKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindGameKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
