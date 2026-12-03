// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindDarwin", platforms: [.macOS("27.3")],
    products: [.library(name: "BindDarwin", targets: ["BindDarwin"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindDarwin", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
