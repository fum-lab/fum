// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindEndpointSecurity", platforms: [.macOS("27.3")],
    products: [.library(name: "BindEndpointSecurity", targets: ["BindEndpointSecurity"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindEndpointSecurity", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
