// swift-tools-version: 6.0

import PackageDescription

let группыSDK = ["A_C", "C_D", "D_G", "G_M", "M_S", "S_T", "T_z"].map { "FUMSDK_" + $0 }
let библиотекиSDK: [Target] = группыSDK.map {
    .target(name: $0, dependencies: ["БиблиотекаSDK"], plugins: [.plugin(name: "FUMBindings", package: "FUM")])
}

let package = Package(
    name: "FUMA",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "fum", targets: ["FUMApp"]),
        .executable(name: "fum-mcp", targets: ["FUMMCPServer"]),
        .executable(name: "fum-ax-vision-sense", targets: ["FUMAXVisionSense"]),
        .executable(name: "fum-attention-loop", targets: ["FUMAttentionLoop"])
    ],
    dependencies: [
        .package(name: "FUM", path: "../../.."),
        .package(name: "FUMStructuringOperatorMemory", path: "../../../Прототипы/память-структурирующих-операторов"),
        .package(name: "КонтейнерНаблюдений", path: "../Packages/КонтейнерНаблюдений"),
        .package(name: "АрхивныйСнимокЗадачи", path: "../Packages/АрхивныйСнимокЗадачи")
    ],
    targets: библиотекиSDK + [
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
        .target(name: "БиблиотекаSDK"),
        .target(name: "ИсполнениеОператора", dependencies: [
            "БиблиотекаSDK",
            "ПутиИсполнения",
            .product(name: "FUMStructuringOperatorMemory", package: "FUMStructuringOperatorMemory"),
            .product(name: "КонтейнерНаблюдений", package: "КонтейнерНаблюдений"),
            .product(name: "АрхивныйСнимокЗадачи", package: "АрхивныйСнимокЗадачи")
        ] + группыSDK.map { .target(name: $0) }, swiftSettings: [.define("FUMA_MACOS"), .define("FUMA_CTLINE")]),
        .target(name: "FUMObservationJournal"),
        .testTarget(name: "ИсполнениеОператораTests", dependencies: ["ИсполнениеОператора"]),
        .testTarget(name: "FUMObservationJournalTests", dependencies: ["FUMObservationJournal"]),
        .executableTarget(name: "FUMMCPServer", dependencies: ["ИсполнениеОператора", "ПутиИсполнения", "FUMObservationJournal"]),
        .executableTarget(name: "FUMAXVisionSense", dependencies: ["ПутиИсполнения", "FUMObservationJournal"]),
        .executableTarget(name: "FUMAttentionLoop", dependencies: ["ПутиИсполнения", "FUMObservationJournal"]),
        .testTarget(name: "ПутиИсполненияTests", dependencies: ["ПутиИсполнения"])
    ]
)
