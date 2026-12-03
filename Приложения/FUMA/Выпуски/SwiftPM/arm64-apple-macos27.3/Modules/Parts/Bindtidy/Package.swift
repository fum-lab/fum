// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindtidy", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindtidy", targets: ["Bindtidy"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindtidy", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
