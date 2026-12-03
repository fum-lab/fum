// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSpatialPreview", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSpatialPreview", targets: ["BindSpatialPreview"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSpatialPreview", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
