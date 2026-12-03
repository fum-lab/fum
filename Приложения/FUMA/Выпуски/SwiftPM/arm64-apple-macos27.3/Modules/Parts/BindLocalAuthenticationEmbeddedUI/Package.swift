// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindLocalAuthenticationEmbeddedUI", platforms: [.macOS("27.3")],
    products: [.library(name: "BindLocalAuthenticationEmbeddedUI", targets: ["BindLocalAuthenticationEmbeddedUI"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindLocalAuthenticationEmbeddedUI", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
