// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindsimd", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindsimd", targets: ["Bindsimd"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindsimd", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
