// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindAVRouting", platforms: [.macOS("27.3")],
    products: [.library(name: "BindAVRouting", targets: ["BindAVRouting"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindAVRouting", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
