// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ВидеопилотИнтервью",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "fum-interview-avatar", targets: ["АватарПилота"])],
    dependencies: [.package(path: "../../../Прототипы/память-структурирующих-операторов")],
    targets: [
        .executableTarget(
            name: "АватарПилота",
            dependencies: [.product(name: "FUMStructuringOperatorMemory", package: "память-структурирующих-операторов")],
            path: ".",
            exclude: [
                "README.md", "голос-пилота.json", "редактура-пилота.json", "уровни-рта.json",
                "подготовить-источник.sh", "распознать-источник.sh", "собрать-сценарий.sh",
                "собрать-выпуск.sh", "проверить-выпуск.sh",
            ],
            sources: ["Аватар.swift"],
            swiftSettings: [.unsafeFlags(["-warnings-as-errors"])]
        ),
    ]
)
