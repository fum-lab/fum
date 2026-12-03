// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindGroupActivities", platforms: [.macOS("27.3")],
    products: [.library(name: "BindGroupActivities", targets: ["BindGroupActivities"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindGroupActivities", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
