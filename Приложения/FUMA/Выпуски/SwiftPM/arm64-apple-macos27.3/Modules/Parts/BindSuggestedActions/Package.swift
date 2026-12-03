// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSuggestedActions", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSuggestedActions", targets: ["BindSuggestedActions"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSuggestedActions", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
