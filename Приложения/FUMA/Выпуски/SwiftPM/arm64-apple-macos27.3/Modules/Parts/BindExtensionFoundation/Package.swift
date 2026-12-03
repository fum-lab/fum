// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindExtensionFoundation", platforms: [.macOS("27.3")],
    products: [.library(name: "BindExtensionFoundation", targets: ["BindExtensionFoundation"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindExtensionFoundation", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
