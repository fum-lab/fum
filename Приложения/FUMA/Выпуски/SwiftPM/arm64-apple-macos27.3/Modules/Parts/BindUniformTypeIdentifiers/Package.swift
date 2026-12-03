// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindUniformTypeIdentifiers", platforms: [.macOS("27.3")],
    products: [.library(name: "BindUniformTypeIdentifiers", targets: ["BindUniformTypeIdentifiers"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindUniformTypeIdentifiers", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
