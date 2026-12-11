// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "БудильникВнимания",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "fum-будильник", targets: ["ПроверкаВнимания"])],
    dependencies: [
        .package(name: "FUMStructuringOperatorMemory", path: "../../../Прототипы/память-структурирующих-операторов"),
        .package(name: "КонтейнерНаблюдений", path: "../../../Приложения/FUMA/Packages/КонтейнерНаблюдений")
    ],
    targets: [
        .executableTarget(
            name: "ПроверкаВнимания",
            dependencies: [
                .product(name: "FUMStructuringOperatorMemory", package: "FUMStructuringOperatorMemory"),
                .product(name: "КонтейнерНаблюдений", package: "КонтейнерНаблюдений")
            ],
            path: ".",
            exclude: ["README.md", "Сверить.swift", "сверить.sh", "определение.json"],
            sources: ["БудильникВнимания.swift", "ПроверкаВнимания.swift"],
            swiftSettings: [.unsafeFlags(["-parse-as-library"])]
        )
    ],
    swiftLanguageModes: [.v6]
)
