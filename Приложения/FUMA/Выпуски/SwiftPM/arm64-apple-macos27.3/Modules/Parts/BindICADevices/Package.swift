// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindICADevices", platforms: [.macOS("27.3")],
    products: [.library(name: "BindICADevices", targets: ["BindICADevices"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindICADevices", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
