// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindAppTrackingTransparency", platforms: [.macOS("27.3")],
    products: [.library(name: "BindAppTrackingTransparency", targets: ["BindAppTrackingTransparency"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindAppTrackingTransparency", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
