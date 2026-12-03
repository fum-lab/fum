// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindImagePlayground", platforms: [.macOS("27.3")],
    products: [.library(name: "BindImagePlayground", targets: ["BindImagePlayground"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindImagePlayground", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
