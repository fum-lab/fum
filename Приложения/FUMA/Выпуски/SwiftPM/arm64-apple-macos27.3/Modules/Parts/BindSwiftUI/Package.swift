// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindSwiftUI", platforms: [.macOS("27.3")],
    products: [.library(name: "BindSwiftUI", targets: ["BindSwiftUI"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindSwiftUI", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
