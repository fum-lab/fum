// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCoreData", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCoreData", targets: ["BindCoreData"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCoreData", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
