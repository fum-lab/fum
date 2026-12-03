// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSwiftData", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSwiftData", targets: ["BindSwiftData"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSwiftData", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
