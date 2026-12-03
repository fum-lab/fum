// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindNowPlaying", platforms: [.macOS("27.3")],
    products: [.library(name: "BindNowPlaying", targets: ["BindNowPlaying"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindNowPlaying", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
