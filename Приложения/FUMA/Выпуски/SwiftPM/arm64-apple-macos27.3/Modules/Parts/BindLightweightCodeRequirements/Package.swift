// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindLightweightCodeRequirements", platforms: [.macOS("27.3")],
    products: [.library(name: "BindLightweightCodeRequirements", targets: ["BindLightweightCodeRequirements"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindLightweightCodeRequirements", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
