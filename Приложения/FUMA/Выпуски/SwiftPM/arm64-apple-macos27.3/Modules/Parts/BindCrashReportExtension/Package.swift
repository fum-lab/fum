// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindCrashReportExtension", platforms: [.macOS("27.3")],
    products: [.library(name: "BindCrashReportExtension", targets: ["BindCrashReportExtension"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindCrashReportExtension", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
