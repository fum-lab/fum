// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindAccelerate", platforms: [.macOS("27.3")],
    products: [.library(name: "BindAccelerate", targets: ["BindAccelerate"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindAccelerate", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
