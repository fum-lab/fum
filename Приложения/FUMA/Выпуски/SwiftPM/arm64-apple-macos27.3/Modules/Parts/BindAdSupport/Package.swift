// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindAdSupport", platforms: [.macOS("27.3")],
    products: [.library(name: "BindAdSupport", targets: ["BindAdSupport"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindAdSupport", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
