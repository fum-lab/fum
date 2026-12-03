// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindMatterSupport", platforms: [.macOS("27.3")],
    products: [.library(name: "BindMatterSupport", targets: ["BindMatterSupport"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindMatterSupport", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
