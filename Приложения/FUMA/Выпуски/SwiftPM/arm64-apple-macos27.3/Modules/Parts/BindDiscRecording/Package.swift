// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindDiscRecording", platforms: [.macOS("27.3")],
    products: [.library(name: "BindDiscRecording", targets: ["BindDiscRecording"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindDiscRecording", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
