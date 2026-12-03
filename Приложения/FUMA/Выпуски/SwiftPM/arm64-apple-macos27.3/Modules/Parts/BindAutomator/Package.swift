// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindAutomator", platforms: [.macOS("27.3")],
    products: [.library(name: "BindAutomator", targets: ["BindAutomator"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindAutomator", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
