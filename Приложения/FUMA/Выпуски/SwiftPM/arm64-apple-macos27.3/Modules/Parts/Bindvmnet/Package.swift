// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindvmnet", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindvmnet", targets: ["Bindvmnet"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindvmnet", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
