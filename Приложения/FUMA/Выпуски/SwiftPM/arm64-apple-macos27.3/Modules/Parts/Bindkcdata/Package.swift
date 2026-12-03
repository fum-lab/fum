// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindkcdata", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindkcdata", targets: ["Bindkcdata"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindkcdata", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
