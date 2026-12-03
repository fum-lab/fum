// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindServiceManagement", platforms: [.macOS("27.3")],
    products: [.library(name: "BindServiceManagement", targets: ["BindServiceManagement"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindServiceManagement", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
