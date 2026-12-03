// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindDataDetection", platforms: [.macOS("27.3")],
    products: [.library(name: "BindDataDetection", targets: ["BindDataDetection"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindDataDetection", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
