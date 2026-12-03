// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindOSLog", platforms: [.macOS("27.3")],
    products: [.library(name: "BindOSLog", targets: ["BindOSLog"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindOSLog", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
