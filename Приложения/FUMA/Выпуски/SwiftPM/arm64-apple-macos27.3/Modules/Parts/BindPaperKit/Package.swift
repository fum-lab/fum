// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindPaperKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindPaperKit", targets: ["BindPaperKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindPaperKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
