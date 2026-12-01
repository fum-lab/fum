// swift-tools-version: 6.0
import PackageDescription

let nativeSupervisor = "Инструменты/fum-otchyotyi-o-zapuskakh-proverok/native-supervisor"
let package = Package(
    name: "FUM",
    platforms: [.macOS(.v13)],
    products: [
        .library(name: "FUMProcessProtocol", targets: ["FUMProcessProtocol"]),
        .executable(name: "фум-публикация-папки-журнала", targets: ["ПубликацияПапкиЖурнала"]),
    ],
    targets: [
        .systemLibrary(
            name: "СистемныеВызовы",
            path: "\(nativeSupervisor)/Sources/СистемныеВызовы"
        ),
        .target(
            name: "FUMProcessProtocol",
            path: "\(nativeSupervisor)/Sources/FUMProcessProtocol",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
        .executableTarget(
            name: "ПубликацияПапкиЖурнала",
            dependencies: ["FUMProcessProtocol", "СистемныеВызовы"],
            path: "\(nativeSupervisor)/Sources/ПубликацияПапкиЖурнала",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])],
            linkerSettings: [.linkedLibrary("swiftDarwin", .when(platforms: [.macOS]))]
        ),
        .testTarget(
            name: "FUMProcessProtocolTests",
            dependencies: ["FUMProcessProtocol"],
            path: "\(nativeSupervisor)/Tests/FUMProcessProtocolTests",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
    ]
)
