// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindQuartzCore", platforms: [.macOS("27.3")],
    products: [.library(name: "BindQuartzCore", targets: ["BindQuartzCore"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindQuartzCore", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
