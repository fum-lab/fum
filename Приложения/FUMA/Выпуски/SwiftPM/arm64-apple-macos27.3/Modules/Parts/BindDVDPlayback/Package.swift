// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindDVDPlayback", platforms: [.macOS("27.3")],
    products: [.library(name: "BindDVDPlayback", targets: ["BindDVDPlayback"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindDVDPlayback", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
