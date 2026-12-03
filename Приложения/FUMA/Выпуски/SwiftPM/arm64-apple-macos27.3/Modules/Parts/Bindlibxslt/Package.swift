// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Bindlibxslt", platforms: [.macOS("27.3")],
    products: [.library(name: "Bindlibxslt", targets: ["Bindlibxslt"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "Bindlibxslt", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
