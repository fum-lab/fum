// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindnotify", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindnotify", targets: ["Bindnotify"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindnotify", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
