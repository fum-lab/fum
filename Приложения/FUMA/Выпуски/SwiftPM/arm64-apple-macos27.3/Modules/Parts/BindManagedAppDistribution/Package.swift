// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindManagedAppDistribution", platforms: [.macOS("27.3")],
    products: [.library(name: "BindManagedAppDistribution", targets: ["BindManagedAppDistribution"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindManagedAppDistribution", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
