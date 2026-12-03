// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSymbols", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSymbols", targets: ["BindSymbols"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSymbols", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
