// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindRealityFoundationCloth", platforms: [.macOS("27.3")],
    products: [.library(name: "BindRealityFoundationCloth", targets: ["BindRealityFoundationCloth"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindRealityFoundationCloth", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
