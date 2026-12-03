// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCreateML", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCreateML", targets: ["BindCreateML"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCreateML", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
