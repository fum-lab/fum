// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindStoreKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindStoreKit", targets: ["BindStoreKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindStoreKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
