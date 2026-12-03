// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindzlib", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindzlib", targets: ["Bindzlib"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindzlib", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
