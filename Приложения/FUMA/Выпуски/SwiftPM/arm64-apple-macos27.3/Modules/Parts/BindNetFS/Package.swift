// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindNetFS", platforms: [.macOS("27.3")],
    products: [.library(name: "BindNetFS", targets: ["BindNetFS"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindNetFS", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
