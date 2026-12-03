// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindlibexslt", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindlibexslt", targets: ["Bindlibexslt"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindlibexslt", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
