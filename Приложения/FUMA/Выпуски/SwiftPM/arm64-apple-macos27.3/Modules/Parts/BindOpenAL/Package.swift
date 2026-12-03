// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindOpenAL", platforms: [.macOS("27.3")],
    products: [.library(name: "BindOpenAL", targets: ["BindOpenAL"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindOpenAL", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
