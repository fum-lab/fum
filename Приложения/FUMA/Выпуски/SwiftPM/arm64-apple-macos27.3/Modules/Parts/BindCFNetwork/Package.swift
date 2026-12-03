// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCFNetwork", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCFNetwork", targets: ["BindCFNetwork"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCFNetwork", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
