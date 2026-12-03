// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindOpenGL", platforms: [.macOS("27.3")],
    products: [.library(name: "BindOpenGL", targets: ["BindOpenGL"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindOpenGL", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
