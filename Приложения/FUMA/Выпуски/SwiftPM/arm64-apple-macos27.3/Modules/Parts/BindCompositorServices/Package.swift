// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCompositorServices", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCompositorServices", targets: ["BindCompositorServices"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCompositorServices", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
