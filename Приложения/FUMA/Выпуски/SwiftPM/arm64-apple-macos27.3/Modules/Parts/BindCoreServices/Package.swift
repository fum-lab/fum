// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCoreServices", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCoreServices", targets: ["BindCoreServices"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCoreServices", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
