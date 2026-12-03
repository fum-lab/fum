// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindiTunesLibrary", platforms: [.macOS("27.3")],
    products: [.library(name: "BindiTunesLibrary", targets: ["BindiTunesLibrary"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindiTunesLibrary", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
