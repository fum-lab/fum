// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindJavaScriptCore", platforms: [.macOS("27.3")],
    products: [.library(name: "BindJavaScriptCore", targets: ["BindJavaScriptCore"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindJavaScriptCore", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
