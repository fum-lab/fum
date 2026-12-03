// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCloudKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCloudKit", targets: ["BindCloudKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCloudKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
