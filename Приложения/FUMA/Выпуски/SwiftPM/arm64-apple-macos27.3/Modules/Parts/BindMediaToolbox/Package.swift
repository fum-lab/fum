// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindMediaToolbox", platforms: [.macOS("27.3")],
    products: [.library(name: "BindMediaToolbox", targets: ["BindMediaToolbox"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindMediaToolbox", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
