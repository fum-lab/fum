// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindMediaIntents", platforms: [.macOS("27.3")],
    products: [.library(name: "BindMediaIntents", targets: ["BindMediaIntents"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindMediaIntents", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
