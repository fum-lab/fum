// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindOpenCL", platforms: [.macOS("27.3")],
    products: [.library(name: "BindOpenCL", targets: ["BindOpenCL"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindOpenCL", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
