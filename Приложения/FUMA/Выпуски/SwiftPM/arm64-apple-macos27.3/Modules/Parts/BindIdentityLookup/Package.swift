// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindIdentityLookup", platforms: [.macOS("27.3")],
    products: [.library(name: "BindIdentityLookup", targets: ["BindIdentityLookup"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindIdentityLookup", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
