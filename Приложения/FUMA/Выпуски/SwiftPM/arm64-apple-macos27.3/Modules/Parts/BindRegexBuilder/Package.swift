// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindRegexBuilder", platforms: [.macOS("27.3")],
    products: [.library(name: "BindRegexBuilder", targets: ["BindRegexBuilder"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindRegexBuilder", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
