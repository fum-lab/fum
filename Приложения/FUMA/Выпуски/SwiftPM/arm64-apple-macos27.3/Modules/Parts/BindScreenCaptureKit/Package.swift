// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindScreenCaptureKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindScreenCaptureKit", targets: ["BindScreenCaptureKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindScreenCaptureKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
