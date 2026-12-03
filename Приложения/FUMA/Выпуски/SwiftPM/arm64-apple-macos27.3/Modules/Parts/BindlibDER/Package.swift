// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindlibDER", platforms: [.macOS("27.3")],
    products: [.library(name: "BindlibDER", targets: ["BindlibDER"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindlibDER", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
