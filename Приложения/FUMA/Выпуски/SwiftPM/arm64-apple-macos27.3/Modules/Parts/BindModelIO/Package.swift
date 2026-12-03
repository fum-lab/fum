// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindModelIO", platforms: [.macOS("27.3")],
    products: [.library(name: "BindModelIO", targets: ["BindModelIO"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindModelIO", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
