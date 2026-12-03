// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindlibunwind", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindlibunwind", targets: ["Bindlibunwind"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindlibunwind", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
