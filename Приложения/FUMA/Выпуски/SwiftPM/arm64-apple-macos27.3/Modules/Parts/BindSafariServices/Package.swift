// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSafariServices", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSafariServices", targets: ["BindSafariServices"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSafariServices", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
