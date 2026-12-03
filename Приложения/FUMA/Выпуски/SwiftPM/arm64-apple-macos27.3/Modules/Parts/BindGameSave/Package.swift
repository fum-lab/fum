// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindGameSave", platforms: [.macOS("27.3")],
    products: [.library(name: "BindGameSave", targets: ["BindGameSave"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindGameSave", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
