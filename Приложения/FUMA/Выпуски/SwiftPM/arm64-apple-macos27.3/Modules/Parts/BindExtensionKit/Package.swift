// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindExtensionKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindExtensionKit", targets: ["BindExtensionKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindExtensionKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
