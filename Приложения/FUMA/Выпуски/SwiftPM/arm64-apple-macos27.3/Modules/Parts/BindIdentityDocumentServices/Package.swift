// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindIdentityDocumentServices", platforms: [.macOS("27.3")],
    products: [.library(name: "BindIdentityDocumentServices", targets: ["BindIdentityDocumentServices"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindIdentityDocumentServices", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
