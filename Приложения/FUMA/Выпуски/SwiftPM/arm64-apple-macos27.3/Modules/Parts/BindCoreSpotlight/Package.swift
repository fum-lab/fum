// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCoreSpotlight", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCoreSpotlight", targets: ["BindCoreSpotlight"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCoreSpotlight", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
