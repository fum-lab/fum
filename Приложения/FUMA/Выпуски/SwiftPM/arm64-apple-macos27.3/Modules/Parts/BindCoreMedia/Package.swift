// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCoreMedia", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCoreMedia", targets: ["BindCoreMedia"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCoreMedia", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
