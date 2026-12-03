// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindRealityFoundation", platforms: [.macOS("27.3")],
    products: [.library(name: "BindRealityFoundation", targets: ["BindRealityFoundation"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindRealityFoundation", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
