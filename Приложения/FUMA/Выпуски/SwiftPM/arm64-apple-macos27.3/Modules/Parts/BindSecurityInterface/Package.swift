// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSecurityInterface", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSecurityInterface", targets: ["BindSecurityInterface"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSecurityInterface", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
