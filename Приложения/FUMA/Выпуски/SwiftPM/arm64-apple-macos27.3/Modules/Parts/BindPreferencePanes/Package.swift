// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindPreferencePanes", platforms: [.macOS("27.3")],
    products: [.library(name: "BindPreferencePanes", targets: ["BindPreferencePanes"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindPreferencePanes", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
