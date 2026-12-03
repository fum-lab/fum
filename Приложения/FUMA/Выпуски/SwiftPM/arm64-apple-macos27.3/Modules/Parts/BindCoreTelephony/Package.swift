// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCoreTelephony", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCoreTelephony", targets: ["BindCoreTelephony"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCoreTelephony", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
