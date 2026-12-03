// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindDeviceCheck", platforms: [.macOS("27.3")],
    products: [.library(name: "BindDeviceCheck", targets: ["BindDeviceCheck"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindDeviceCheck", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
