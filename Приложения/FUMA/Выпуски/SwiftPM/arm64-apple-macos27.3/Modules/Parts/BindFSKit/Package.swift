// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindFSKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindFSKit", targets: ["BindFSKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindFSKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
