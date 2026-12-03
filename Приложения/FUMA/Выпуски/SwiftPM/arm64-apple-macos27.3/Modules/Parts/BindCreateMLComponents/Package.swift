// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCreateMLComponents", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCreateMLComponents", targets: ["BindCreateMLComponents"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCreateMLComponents", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
