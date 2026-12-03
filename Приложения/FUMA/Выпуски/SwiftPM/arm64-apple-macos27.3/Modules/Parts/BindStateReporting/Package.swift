// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindStateReporting", platforms: [.macOS("27.3")],
    products: [.library(name: "BindStateReporting", targets: ["BindStateReporting"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindStateReporting", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
