// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindLinkSecurity", platforms: [.macOS("27.3")],
    products: [.library(name: "BindLinkSecurity", targets: ["BindLinkSecurity"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindLinkSecurity", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
