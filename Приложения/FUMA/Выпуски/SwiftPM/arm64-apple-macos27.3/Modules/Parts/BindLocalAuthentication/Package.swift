// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindLocalAuthentication", platforms: [.macOS("27.3")],
    products: [.library(name: "BindLocalAuthentication", targets: ["BindLocalAuthentication"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindLocalAuthentication", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
