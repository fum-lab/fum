// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSecurity", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSecurity", targets: ["BindSecurity"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSecurity", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
