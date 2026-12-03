// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSafetyKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSafetyKit", targets: ["BindSafetyKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSafetyKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
