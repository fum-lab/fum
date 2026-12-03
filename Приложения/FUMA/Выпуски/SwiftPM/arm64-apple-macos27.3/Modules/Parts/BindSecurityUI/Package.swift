// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSecurityUI", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSecurityUI", targets: ["BindSecurityUI"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSecurityUI", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
