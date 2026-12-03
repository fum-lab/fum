// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindXPC", platforms: [.macOS("27.3")],
    products: [.library(name: "BindXPC", targets: ["BindXPC"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindXPC", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
