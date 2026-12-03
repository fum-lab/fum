// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindPhotos", platforms: [.macOS("27.3")],
    products: [.library(name: "BindPhotos", targets: ["BindPhotos"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindPhotos", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
