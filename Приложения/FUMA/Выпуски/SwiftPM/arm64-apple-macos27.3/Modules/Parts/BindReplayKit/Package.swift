// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindReplayKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindReplayKit", targets: ["BindReplayKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindReplayKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
