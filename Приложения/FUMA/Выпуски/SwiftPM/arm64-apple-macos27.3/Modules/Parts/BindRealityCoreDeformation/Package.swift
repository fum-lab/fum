// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindRealityCoreDeformation", platforms: [.macOS("27.3")],
    products: [.library(name: "BindRealityCoreDeformation", targets: ["BindRealityCoreDeformation"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindRealityCoreDeformation", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
