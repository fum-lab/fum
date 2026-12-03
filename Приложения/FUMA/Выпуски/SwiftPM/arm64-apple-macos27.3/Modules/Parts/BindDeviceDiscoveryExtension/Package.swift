// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindDeviceDiscoveryExtension", platforms: [.macOS("27.3")],
    products: [.library(name: "BindDeviceDiscoveryExtension", targets: ["BindDeviceDiscoveryExtension"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindDeviceDiscoveryExtension", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
