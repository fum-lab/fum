// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FUMRehearsal",
    platforms: [.macOS(.v14)],
    products: [.library(name: "FUMRehearsal", targets: ["FUMRehearsal"])],
    dependencies: [
        .package(name: "FUMStructuringOperatorMemory", path: "../../../Прототипы/память-структурирующих-операторов")
    ],
    targets: [
        .target(name: "FUMRehearsal", dependencies: [
            .product(name: "FUMStructuringOperatorMemory", package: "FUMStructuringOperatorMemory")
        ], path: "ScreenCaptureKit", swiftSettings: [
            .unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])
        ])
    ]
)
