// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "FUMA",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "fum", targets: ["FUMApp"]),
        .executable(name: "fum-text-window", targets: ["FUMTextWindow"]),
        .executable(name: "fum-mcp", targets: ["FUMMCPServer"]),
        .executable(name: "fum-ax-vision-sense", targets: ["FUMAXVisionSense"]),
        .executable(name: "fum-attention-loop", targets: ["FUMAttentionLoop"])
    ],
    dependencies: [
        .package(name: "FUMRehearsal", path: "../../../fuma/packages/репетиция-эфира"),
        .package(name: "FUMPureModelStep", path: "../../../Прототипы/чистый-модельный-шаг"),
        .package(name: "FUMSDK", path: "../Выпуски/SwiftPM/arm64-apple-macos27.3/Modules"),
        .package(name: "FUMStructuringOperatorMemory", path: "../../../Прототипы/память-структурирующих-операторов"),
        .package(name: "КонтейнерНаблюдений", path: "../Packages/КонтейнерНаблюдений"),
        .package(name: "ИсторияВерсий", path: "../Packages/ИсторияВерсий"),
        .package(name: "АрхивныйСнимокЗадачи", path: "../Packages/АрхивныйСнимокЗадачи")
    ],
    targets: [
        .executableTarget(
            name: "FUMTextWindow",
            dependencies: [
                "ПутиИсполнения",
                .product(name: "FUMRehearsal", package: "FUMRehearsal"),
                .product(name: "FUMPureModelStep", package: "FUMPureModelStep"),
                .product(name: "КонтейнерНаблюдений", package: "КонтейнерНаблюдений"),
                .product(name: "FUMStructuringOperatorMemory", package: "FUMStructuringOperatorMemory"),
                .product(name: "ИсторияВерсий", package: "ИсторияВерсий"),
            ],
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
        .executableTarget(
            name: "FUMApp",
            dependencies: ["CMpvShim", "ПутиИсполнения", "ИсполнениеОператора", "FUMObservationJournal"],
            linkerSettings: [
                .linkedFramework("OpenGL"),
                .linkedLibrary("mpv")
            ]
        ),
        .target(
            name: "CMpvShim",
            dependencies: ["CMpvSystem"],
            publicHeadersPath: "include",
            linkerSettings: [
                .linkedFramework("OpenGL"),
                .linkedLibrary("mpv")
            ]
        ),
        .systemLibrary(name: "CMpvSystem", pkgConfig: "mpv", providers: [.brew(["mpv"])]),
        .target(name: "ПутиИсполнения"),
        .target(name: "ИсполнениеОператора", dependencies: [
            .product(name: "FUMSDK", package: "FUMSDK"),
            "ПутиИсполнения",
            .product(name: "FUMStructuringOperatorMemory", package: "FUMStructuringOperatorMemory"),
            .product(name: "КонтейнерНаблюдений", package: "КонтейнерНаблюдений"),
            .product(name: "ИсторияВерсий", package: "ИсторияВерсий"),
            .product(name: "АрхивныйСнимокЗадачи", package: "АрхивныйСнимокЗадачи")
        ], swiftSettings: [.define("FUMA_MACOS"), .define("FUMA_CTLINE")]),
        .target(name: "FUMObservationJournal"),
        .testTarget(name: "ИсполнениеОператораTests", dependencies: ["ИсполнениеОператора"]),
        .testTarget(name: "FUMObservationJournalTests", dependencies: ["FUMObservationJournal"]),
        .executableTarget(name: "FUMMCPServer", dependencies: ["ИсполнениеОператора", "ПутиИсполнения", "FUMObservationJournal"]),
        .executableTarget(name: "FUMAXVisionSense", dependencies: ["ПутиИсполнения", "FUMObservationJournal"]),
        .executableTarget(name: "FUMAttentionLoop", dependencies: ["ПутиИсполнения", "FUMObservationJournal"]),
        .testTarget(name: "ПутиИсполненияTests", dependencies: ["ПутиИсполнения"])
    ],
    swiftLanguageModes: [.v6]
)
