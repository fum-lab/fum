// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindDeclaredAgeRange", platforms: [.macOS("27.3")],
    products: [.library(name: "BindDeclaredAgeRange", targets: ["BindDeclaredAgeRange"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindDeclaredAgeRange", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
