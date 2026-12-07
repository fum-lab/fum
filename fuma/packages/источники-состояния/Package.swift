// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FUMAStateCoverage",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "проверить-источники-состояния", targets: ["StateCoverageCLI"])],
    targets: [
        .target(name: "StateCoverage"),
        .executableTarget(name: "StateCoverageCLI", dependencies: ["StateCoverage"]),
        .testTarget(name: "StateCoverageTests", dependencies: ["StateCoverage"])
    ]
)
