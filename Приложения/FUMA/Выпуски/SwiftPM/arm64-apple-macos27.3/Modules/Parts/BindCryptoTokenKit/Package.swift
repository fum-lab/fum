// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCryptoTokenKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCryptoTokenKit", targets: ["BindCryptoTokenKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCryptoTokenKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
