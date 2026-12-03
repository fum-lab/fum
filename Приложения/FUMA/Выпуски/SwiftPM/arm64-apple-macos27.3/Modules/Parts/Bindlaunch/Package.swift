// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindlaunch", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindlaunch", targets: ["Bindlaunch"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindlaunch", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
