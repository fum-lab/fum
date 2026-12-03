// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindFinderSync", platforms: [.macOS("27.3")],
    products: [.library(name: "BindFinderSync", targets: ["BindFinderSync"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindFinderSync", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
