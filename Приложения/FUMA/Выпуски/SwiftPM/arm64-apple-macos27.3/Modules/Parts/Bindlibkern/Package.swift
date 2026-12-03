// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindlibkern", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindlibkern", targets: ["Bindlibkern"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindlibkern", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
