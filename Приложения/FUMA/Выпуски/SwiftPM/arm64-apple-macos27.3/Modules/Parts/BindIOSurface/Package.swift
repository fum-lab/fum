// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindIOSurface", platforms: [.macOS("27.3")],
    products: [.library(name: "BindIOSurface", targets: ["BindIOSurface"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindIOSurface", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
