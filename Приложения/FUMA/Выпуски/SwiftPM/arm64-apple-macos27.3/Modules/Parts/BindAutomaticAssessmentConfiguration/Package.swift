// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "BindAutomaticAssessmentConfiguration", platforms: [.macOS("27.3")],
    products: [.library(name: "BindAutomaticAssessmentConfiguration", targets: ["BindAutomaticAssessmentConfiguration"])],
    dependencies: [.package(path: "../Bridge")],
    targets: [
        .target(name: "BindAutomaticAssessmentConfiguration", dependencies: [.product(name: "Bridge", package: "Bridge")], path: "Sources")
    ]
)
