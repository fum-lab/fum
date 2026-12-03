// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindEventKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindEventKit", targets: ["BindEventKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindEventKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
