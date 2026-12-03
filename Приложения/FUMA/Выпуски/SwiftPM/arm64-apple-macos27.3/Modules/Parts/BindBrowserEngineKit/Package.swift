// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindBrowserEngineKit", platforms: [.macOS("27.3")],
    products: [.library(name: "BindBrowserEngineKit", targets: ["BindBrowserEngineKit"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindBrowserEngineKit", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
