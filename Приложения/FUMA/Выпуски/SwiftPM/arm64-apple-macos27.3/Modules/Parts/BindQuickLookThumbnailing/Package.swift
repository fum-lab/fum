// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindQuickLookThumbnailing", platforms: [.macOS("27.3")],
    products: [.library(name: "BindQuickLookThumbnailing", targets: ["BindQuickLookThumbnailing"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindQuickLookThumbnailing", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
