// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCarKey", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCarKey", targets: ["BindCarKey"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCarKey", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
