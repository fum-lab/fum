// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindComputeGraph", platforms: [.macOS("27.3")],
    products: [.library(name: "BindComputeGraph", targets: ["BindComputeGraph"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindComputeGraph", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
