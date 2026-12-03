// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindFileProvider", platforms: [.macOS("27.3")],
    products: [.library(name: "BindFileProvider", targets: ["BindFileProvider"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindFileProvider", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
