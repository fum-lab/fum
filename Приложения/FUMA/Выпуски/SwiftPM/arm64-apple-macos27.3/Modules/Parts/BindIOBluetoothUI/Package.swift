// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindIOBluetoothUI", platforms: [.macOS("27.3")],
    products: [.library(name: "BindIOBluetoothUI", targets: ["BindIOBluetoothUI"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindIOBluetoothUI", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
