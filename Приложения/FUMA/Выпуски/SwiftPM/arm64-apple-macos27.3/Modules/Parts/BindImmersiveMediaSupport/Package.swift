// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindImmersiveMediaSupport", platforms: [.macOS("27.3")],
    products: [.library(name: "BindImmersiveMediaSupport", targets: ["BindImmersiveMediaSupport"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindImmersiveMediaSupport", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
