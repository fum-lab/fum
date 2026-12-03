// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindGeoToolbox", platforms: [.macOS("27.3")],
    products: [.library(name: "BindGeoToolbox", targets: ["BindGeoToolbox"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindGeoToolbox", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
