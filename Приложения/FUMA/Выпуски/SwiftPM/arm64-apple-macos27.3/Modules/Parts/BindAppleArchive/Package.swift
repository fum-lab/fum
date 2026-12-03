// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindAppleArchive", platforms: [.macOS("27.3")],
    products: [.library(name: "BindAppleArchive", targets: ["BindAppleArchive"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindAppleArchive", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
