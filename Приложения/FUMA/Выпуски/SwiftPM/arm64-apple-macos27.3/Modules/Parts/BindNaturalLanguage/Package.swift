// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindNaturalLanguage", platforms: [.macOS("27.3")],
    products: [.library(name: "BindNaturalLanguage", targets: ["BindNaturalLanguage"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindNaturalLanguage", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
