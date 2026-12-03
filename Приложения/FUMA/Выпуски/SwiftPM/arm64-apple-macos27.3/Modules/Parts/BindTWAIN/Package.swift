// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindTWAIN", platforms: [.macOS("27.3")],
    products: [.library(name: "BindTWAIN", targets: ["BindTWAIN"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindTWAIN", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
