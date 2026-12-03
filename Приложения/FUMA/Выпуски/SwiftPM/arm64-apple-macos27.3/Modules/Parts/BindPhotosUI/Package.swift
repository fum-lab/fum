// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindPhotosUI", platforms: [.macOS("27.3")],
    products: [.library(name: "BindPhotosUI", targets: ["BindPhotosUI"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindPhotosUI", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
