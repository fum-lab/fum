// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindOSAKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindOSAKit", targets: ["BindOSAKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindOSAKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
