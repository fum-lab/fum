// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindDiskArbitration", platforms: [.macOS("27.3")],
    products: [.library(name: "BindDiskArbitration", targets: ["BindDiskArbitration"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindDiskArbitration", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
