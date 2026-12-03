// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindDeveloperToolsSupport", platforms: [.macOS("27.3")],
    products: [.library(name: "BindDeveloperToolsSupport", targets: ["BindDeveloperToolsSupport"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindDeveloperToolsSupport", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
