// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bridge", platforms: [.macOS("27.3")],
    products: [.library(name: "Bridge", targets: ["БиблиотекаSDK"])],
    dependencies: [],
    targets: [
        .target(name: "БиблиотекаSDK", path: "Sources")
    ]
)
