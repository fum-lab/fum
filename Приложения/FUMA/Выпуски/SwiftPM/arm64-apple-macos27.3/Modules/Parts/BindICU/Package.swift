// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindICU", platforms: [.macOS("27.3")],
    products: [.library(name: "BindICU", targets: ["BindICU"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindICU", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
