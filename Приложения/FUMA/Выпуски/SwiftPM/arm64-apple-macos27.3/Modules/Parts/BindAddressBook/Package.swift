// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindAddressBook", platforms: [.macOS("27.3")],
    products: [.library(name: "BindAddressBook", targets: ["BindAddressBook"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindAddressBook", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
