// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindHealthKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindHealthKit", targets: ["BindHealthKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindHealthKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
