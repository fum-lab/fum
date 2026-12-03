// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindForceFeedback", platforms: [.macOS("27.3")],
    products: [.library(name: "BindForceFeedback", targets: ["BindForceFeedback"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindForceFeedback", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
