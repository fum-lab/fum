// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSystemConfiguration", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSystemConfiguration", targets: ["BindSystemConfiguration"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSystemConfiguration", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
