// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindBackgroundAssets", platforms: [.macOS("27.3")],
    products: [.library(name: "BindBackgroundAssets", targets: ["BindBackgroundAssets"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindBackgroundAssets", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
