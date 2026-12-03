// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindPencilKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindPencilKit", targets: ["BindPencilKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindPencilKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
