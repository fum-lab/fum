// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCoreAIDelegates", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCoreAIDelegates", targets: ["BindCoreAIDelegates"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCoreAIDelegates", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
