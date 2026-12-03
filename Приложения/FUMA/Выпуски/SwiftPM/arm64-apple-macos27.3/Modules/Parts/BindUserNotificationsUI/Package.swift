// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindUserNotificationsUI", platforms: [.macOS("27.3")],
    products: [.library(name: "BindUserNotificationsUI", targets: ["BindUserNotificationsUI"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindUserNotificationsUI", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
