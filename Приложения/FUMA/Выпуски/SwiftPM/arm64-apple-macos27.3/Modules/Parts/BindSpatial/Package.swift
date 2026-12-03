// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSpatial", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSpatial", targets: ["BindSpatial"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSpatial", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
