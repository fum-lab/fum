// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindGLKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindGLKit", targets: ["BindGLKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindGLKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
