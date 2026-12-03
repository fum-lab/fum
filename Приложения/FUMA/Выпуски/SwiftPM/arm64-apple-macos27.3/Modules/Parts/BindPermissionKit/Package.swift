// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindPermissionKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindPermissionKit", targets: ["BindPermissionKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindPermissionKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
