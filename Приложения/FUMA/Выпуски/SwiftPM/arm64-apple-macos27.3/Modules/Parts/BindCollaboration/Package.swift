// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCollaboration", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCollaboration", targets: ["BindCollaboration"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCollaboration", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
