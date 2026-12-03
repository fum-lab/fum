// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindasl", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindasl", targets: ["Bindasl"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindasl", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
