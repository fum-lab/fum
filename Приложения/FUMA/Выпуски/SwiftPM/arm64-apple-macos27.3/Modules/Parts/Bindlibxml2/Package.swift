// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindlibxml2", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindlibxml2", targets: ["Bindlibxml2"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindlibxml2", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
