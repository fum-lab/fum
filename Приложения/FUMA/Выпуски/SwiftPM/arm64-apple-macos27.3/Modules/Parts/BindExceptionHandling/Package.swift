// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindExceptionHandling", platforms: [.macOS("27.3")],
    products: [.library(name: "BindExceptionHandling", targets: ["BindExceptionHandling"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindExceptionHandling", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
