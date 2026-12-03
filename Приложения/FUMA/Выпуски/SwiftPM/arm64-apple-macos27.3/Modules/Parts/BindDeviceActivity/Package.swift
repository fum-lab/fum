// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindDeviceActivity", platforms: [.macOS("27.3")],
    products: [.library(name: "BindDeviceActivity", targets: ["BindDeviceActivity"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindDeviceActivity", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
