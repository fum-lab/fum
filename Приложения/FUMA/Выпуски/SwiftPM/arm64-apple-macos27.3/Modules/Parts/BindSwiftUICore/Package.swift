// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSwiftUICore", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSwiftUICore", targets: ["BindSwiftUICore"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSwiftUICore", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
