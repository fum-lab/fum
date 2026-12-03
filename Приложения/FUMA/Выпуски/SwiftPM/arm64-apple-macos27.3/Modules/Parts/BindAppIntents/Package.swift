// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindAppIntents", platforms: [.macOS("27.3")],
    products: [.library(name: "BindAppIntents", targets: ["BindAppIntents"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindAppIntents", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
