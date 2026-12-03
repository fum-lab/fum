// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindObjectiveC", platforms: [.macOS("27.3")],
    products: [.library(name: "BindObjectiveC", targets: ["BindObjectiveC"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindObjectiveC", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
