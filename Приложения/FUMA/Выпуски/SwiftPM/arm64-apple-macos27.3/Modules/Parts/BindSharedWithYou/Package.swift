// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSharedWithYou", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSharedWithYou", targets: ["BindSharedWithYou"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSharedWithYou", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
