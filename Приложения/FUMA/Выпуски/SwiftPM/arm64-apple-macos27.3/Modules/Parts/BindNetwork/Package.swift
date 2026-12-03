// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindNetwork", platforms: [.macOS("27.3")],
    products: [.library(name: "BindNetwork", targets: ["BindNetwork"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindNetwork", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
