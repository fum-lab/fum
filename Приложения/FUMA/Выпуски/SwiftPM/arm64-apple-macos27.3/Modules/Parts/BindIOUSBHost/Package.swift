// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindIOUSBHost", platforms: [.macOS("27.3")],
    products: [.library(name: "BindIOUSBHost", targets: ["BindIOUSBHost"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindIOUSBHost", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
