// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "ИсторияВерсий",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "ИсторияВерсий", targets: ["ИсторияВерсий"]),
        .executable(name: "fum-history", targets: ["FUMHistoryCLI"]),
        .executable(name: "проверка-повтора-узла", targets: ["ПроверкаПовтораУзла"]),
    ],
    dependencies: [
        .package(name: "FUMStructuringOperatorMemory", path: "../../../../Прототипы/память-структурирующих-операторов"),
        .package(name: "КонтейнерНаблюдений", path: "../КонтейнерНаблюдений"),
    ],
    targets: [
        .target(name: "ИсторияВерсий", dependencies: [
            .product(name: "FUMStructuringOperatorMemory", package: "FUMStructuringOperatorMemory"),
            .product(name: "КонтейнерНаблюдений", package: "КонтейнерНаблюдений"),
        ]),
        .executableTarget(name: "FUMHistoryCLI", dependencies: ["ИсторияВерсий"]),
        .testTarget(name: "FUMVersionHistoryTests", dependencies: ["ИсторияВерсий"], path: "Tests/ИсторияВерсийTests"),
        .executableTarget(name: "ПроверкаПовтораУзла", dependencies: ["ИсторияВерсий"], path: "Tests/ПроверкаПовтораУзла"),
    ],
    swiftLanguageModes: [.v6]
)
