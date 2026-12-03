// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindWeatherKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindWeatherKit", targets: ["BindWeatherKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindWeatherKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
