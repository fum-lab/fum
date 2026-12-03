// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCoreBluetooth", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCoreBluetooth", targets: ["BindCoreBluetooth"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCoreBluetooth", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
