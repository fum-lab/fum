// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindunwind", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindunwind", targets: ["Bindunwind"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindunwind", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
