// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSwift", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSwift", targets: ["BindSwift"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSwift", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
