// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindAuthenticationServices", platforms: [.macOS("27.3")],
    products: [.library(name: "BindAuthenticationServices", targets: ["BindAuthenticationServices"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindAuthenticationServices", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
