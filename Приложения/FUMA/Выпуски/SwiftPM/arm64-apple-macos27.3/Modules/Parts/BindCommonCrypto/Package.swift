// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCommonCrypto", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCommonCrypto", targets: ["BindCommonCrypto"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCommonCrypto", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
