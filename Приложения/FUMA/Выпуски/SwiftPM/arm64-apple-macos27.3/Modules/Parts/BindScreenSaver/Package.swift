// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindScreenSaver", platforms: [.macOS("27.3")],
    products: [.library(name: "BindScreenSaver", targets: ["BindScreenSaver"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindScreenSaver", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
