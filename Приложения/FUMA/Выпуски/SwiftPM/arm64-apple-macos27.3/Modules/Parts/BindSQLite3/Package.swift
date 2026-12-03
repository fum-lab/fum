// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSQLite3", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSQLite3", targets: ["BindSQLite3"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSQLite3", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
