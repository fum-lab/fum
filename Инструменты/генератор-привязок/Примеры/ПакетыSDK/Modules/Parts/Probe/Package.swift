// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Probe", platforms: [.macOS("27.3")],
    products: [],
    dependencies: [.package(path: "../Bridge"), .package(path: "../BindARKit"), .package(path: "../BindAccounts"), .package(path: "../BindAppKit")],
    targets: [
        .executableTarget(name: "Probe", dependencies: [.product(name: "Bridge", package: "Bridge"), .product(name: "BindARKit", package: "BindARKit"), .product(name: "BindAccounts", package: "BindAccounts"), .product(name: "BindAppKit", package: "BindAppKit")], path: "Sources")
    ]
)
