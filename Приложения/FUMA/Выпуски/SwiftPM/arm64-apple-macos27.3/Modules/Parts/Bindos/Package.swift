// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindos", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindos", targets: ["Bindos"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindos", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
