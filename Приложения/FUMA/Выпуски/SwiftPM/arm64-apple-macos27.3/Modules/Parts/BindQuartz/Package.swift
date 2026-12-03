// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindQuartz", platforms: [.macOS("27.3")],
    products: [.library(name: "BindQuartz", targets: ["BindQuartz"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindQuartz", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
