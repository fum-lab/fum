// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindos_object", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindos_object", targets: ["Bindos_object"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindos_object", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
