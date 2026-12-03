// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindRealityCoreTextureProcessing", platforms: [.macOS("27.3")],
    products: [.library(name: "BindRealityCoreTextureProcessing", targets: ["BindRealityCoreTextureProcessing"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindRealityCoreTextureProcessing", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
