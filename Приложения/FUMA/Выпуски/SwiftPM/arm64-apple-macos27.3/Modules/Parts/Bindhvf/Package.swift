// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindhvf", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindhvf", targets: ["Bindhvf"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindhvf", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
