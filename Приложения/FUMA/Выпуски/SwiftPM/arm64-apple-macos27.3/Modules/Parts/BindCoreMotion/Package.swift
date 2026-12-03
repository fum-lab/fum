// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCoreMotion", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCoreMotion", targets: ["BindCoreMotion"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCoreMotion", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
