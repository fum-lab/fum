// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCoreVideo", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCoreVideo", targets: ["BindCoreVideo"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCoreVideo", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
