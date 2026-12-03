// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindVideoSubscriberAccount", platforms: [.macOS("27.3")],
    products: [.library(name: "BindVideoSubscriberAccount", targets: ["BindVideoSubscriberAccount"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindVideoSubscriberAccount", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
