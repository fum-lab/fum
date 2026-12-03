// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindDirectoryService", platforms: [.macOS("27.3")],
    products: [.library(name: "BindDirectoryService", targets: ["BindDirectoryService"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindDirectoryService", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
