// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindLiveCommunicationKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindLiveCommunicationKit", targets: ["BindLiveCommunicationKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindLiveCommunicationKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
