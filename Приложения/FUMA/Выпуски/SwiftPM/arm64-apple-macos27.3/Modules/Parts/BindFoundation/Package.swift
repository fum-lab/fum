// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindFoundation", platforms: [.macOS("27.3")],
    products: [.library(name: "BindFoundation", targets: ["BindFoundation"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindFoundation", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
