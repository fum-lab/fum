// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindParavirtualizedGraphics", platforms: [.macOS("27.3")],
    products: [.library(name: "BindParavirtualizedGraphics", targets: ["BindParavirtualizedGraphics"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindParavirtualizedGraphics", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
