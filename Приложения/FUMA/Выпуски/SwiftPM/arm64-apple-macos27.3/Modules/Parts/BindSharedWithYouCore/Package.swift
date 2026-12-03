// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSharedWithYouCore", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSharedWithYouCore", targets: ["BindSharedWithYouCore"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSharedWithYouCore", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
