// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCoreMediaIO", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCoreMediaIO", targets: ["BindCoreMediaIO"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCoreMediaIO", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
