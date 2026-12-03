// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindIOBluetooth", platforms: [.macOS("27.3")],
    products: [.library(name: "BindIOBluetooth", targets: ["BindIOBluetooth"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindIOBluetooth", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
