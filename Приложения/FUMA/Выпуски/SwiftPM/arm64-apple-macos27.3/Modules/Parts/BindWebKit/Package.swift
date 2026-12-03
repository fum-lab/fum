// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindWebKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindWebKit", targets: ["BindWebKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindWebKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
