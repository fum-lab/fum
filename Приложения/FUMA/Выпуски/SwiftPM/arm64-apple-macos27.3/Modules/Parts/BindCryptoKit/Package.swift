// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCryptoKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCryptoKit", targets: ["BindCryptoKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCryptoKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
