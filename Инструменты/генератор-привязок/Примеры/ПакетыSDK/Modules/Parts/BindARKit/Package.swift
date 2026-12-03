// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindARKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindARKit", targets: ["BindARKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindARKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
