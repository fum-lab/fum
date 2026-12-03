// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindInputMethodKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindInputMethodKit", targets: ["BindInputMethodKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindInputMethodKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
