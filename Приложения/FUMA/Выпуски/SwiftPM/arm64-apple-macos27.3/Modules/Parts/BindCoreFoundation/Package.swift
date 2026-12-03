// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCoreFoundation", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCoreFoundation", targets: ["BindCoreFoundation"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCoreFoundation", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
