// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindUserNotifications", platforms: [.macOS("27.3")],
    products: [.library(name: "BindUserNotifications", targets: ["BindUserNotifications"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindUserNotifications", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
