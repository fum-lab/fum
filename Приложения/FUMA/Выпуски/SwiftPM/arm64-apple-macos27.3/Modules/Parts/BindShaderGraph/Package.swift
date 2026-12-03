// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindShaderGraph", platforms: [.macOS("27.3")],
    products: [.library(name: "BindShaderGraph", targets: ["BindShaderGraph"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindShaderGraph", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
