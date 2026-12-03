// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindShazamKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindShazamKit", targets: ["BindShazamKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindShazamKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
