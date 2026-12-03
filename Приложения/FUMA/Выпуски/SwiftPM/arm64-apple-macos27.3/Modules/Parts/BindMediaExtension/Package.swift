// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindMediaExtension", platforms: [.macOS("27.3")],
    products: [.library(name: "BindMediaExtension", targets: ["BindMediaExtension"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindMediaExtension", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
