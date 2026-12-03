// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCoreGraphics", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCoreGraphics", targets: ["BindCoreGraphics"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCoreGraphics", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
