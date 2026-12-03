// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindTcl", platforms: [.macOS("27.3")],
    products: [.library(name: "BindTcl", targets: ["BindTcl"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindTcl", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
