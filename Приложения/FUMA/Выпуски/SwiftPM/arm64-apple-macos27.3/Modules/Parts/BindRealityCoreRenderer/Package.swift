// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindRealityCoreRenderer", platforms: [.macOS("27.3")],
    products: [.library(name: "BindRealityCoreRenderer", targets: ["BindRealityCoreRenderer"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindRealityCoreRenderer", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
