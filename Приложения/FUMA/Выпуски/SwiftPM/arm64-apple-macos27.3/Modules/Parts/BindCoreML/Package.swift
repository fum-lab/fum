// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCoreML", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCoreML", targets: ["BindCoreML"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCoreML", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
