// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "КонтейнерНаблюдений",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "КонтейнерНаблюдений", targets: ["КонтейнерНаблюдений"]),
        .executable(name: "писатель-контейнера", targets: ["ПисательКонтейнера"]),
        .executable(name: "читатель-контейнера", targets: ["ЧитательКонтейнера"]),
        .executable(name: "восстановитель-контейнера", targets: ["ВосстановительКонтейнера"]),
        .executable(name: "профиль-контейнера", targets: ["ПрофильКонтейнера"])
    ],
    targets: [
        .target(name: "CFUMArchivePOSIX"),
        .systemLibrary(name: "CLinuxArchiveCrypto", pkgConfig: "libcrypto", providers: [.apt(["libssl-dev"])]),
        .target(name: "КонтейнерНаблюдений", dependencies: [
            "CFUMArchivePOSIX",
            .target(name: "CLinuxArchiveCrypto", condition: .when(platforms: [.linux]))
        ]),
        .executableTarget(name: "ПисательКонтейнера", dependencies: ["КонтейнерНаблюдений"]),
        .executableTarget(name: "ЧитательКонтейнера", dependencies: ["КонтейнерНаблюдений"]),
        .executableTarget(name: "ВосстановительКонтейнера", dependencies: ["КонтейнерНаблюдений"]),
        .executableTarget(name: "ПрофильКонтейнера", dependencies: ["КонтейнерНаблюдений"]),
        .testTarget(name: "КонтейнерНаблюденийTests", dependencies: ["КонтейнерНаблюдений"])
    ],
    swiftLanguageModes: [.v6]
)
