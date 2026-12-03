// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindrpc", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindrpc", targets: ["Bindrpc"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindrpc", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
