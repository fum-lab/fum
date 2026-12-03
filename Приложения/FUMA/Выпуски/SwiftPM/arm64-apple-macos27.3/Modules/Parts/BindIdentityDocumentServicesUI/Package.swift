// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindIdentityDocumentServicesUI", platforms: [.macOS("27.3")],
    products: [.library(name: "BindIdentityDocumentServicesUI", targets: ["BindIdentityDocumentServicesUI"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindIdentityDocumentServicesUI", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
