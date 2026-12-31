// swift-tools-version: 6.0
import PackageDescription
import Foundation

let кореньGit = URL(fileURLWithPath: #filePath).deletingLastPathComponent().path
let sdkGit = кореньGit + "/.fum-sdk/git2-kommit"
let естьGit = FileManager.default.fileExists(atPath: sdkGit + "/lib/libgit2.dylib")
let импортGit = естьGit ? ["-I", кореньGit + "/Приложения/FUMA/Привязки/libgit2/CGit2", "-Xcc", "-I" + sdkGit + "/include"] : []
let связьGit = естьGit ? ["-L" + sdkGit + "/lib", "-Xlinker", "-rpath", "-Xlinker", sdkGit + "/lib"] : []

let package = Package(
    name: "FUM",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "fum-konstruktor", targets: ["FUMConstructor"]),
        .executable(name: "fum-sravnitj-webkit", targets: ["FUMWebKitComparison"]),
        .executable(name: "fum-priyom", targets: ["FUMIntake"]),
        .plugin(name: "FUMBindings", targets: ["FUMBindings"]),
        .executable(name: "fum-linux", targets: ["МашинаLinux"]),
        .executable(name: "фум-привязки", targets: ["FUMBindingGenerator"]),
        .executable(name: "fum-send", targets: ["ПередачаФайлов"]),
        .executable(name: "fum-kommit", targets: ["kommit"]),
        .executable(name: "fum-modelj-khoda", targets: ["modeljkhoda"]),
        .executable(name: "fum-fon", targets: ["ФоноваяКарточка"]),
        .executable(name: "fum-dispetcher-processov", targets: ["ДиспетчерПроцессов"]),
        .executable(name: "fum-podgotovitj-agenta", targets: ["ПодготовкаАгента"]),
        .executable(name: "fum-vremya-testov", targets: ["ВремяТестовFUMA"]),
        .library(name: "FUMProcessProtocol", targets: ["FUMProcessProtocol"]),
        .executable(name: "fum-process-supervisor", targets: ["FUMProcessSupervisor"]),
        .executable(name: "fum-process-anchor", targets: ["FUMProcessAnchor"]),
        .executable(name: "fum-anchor-witness", targets: ["FUMAnchorWitness"]),
        .executable(name: "фум-публикация-папки-журнала", targets: ["ПубликацияПапкиЖурнала"]),
        .executable(name: "фум-запуск-публикатора-журнала", targets: ["ЗапускПубликатораЖурнала"]),
        .executable(name: "фум-проверка-начальной-среды", targets: ["ФУМПроверкаНачальнойСреды"]),
    ],
    targets: [
        .target(name: "FUMRehearsal", dependencies: ["FUMStructuringOperatorMemory"], path: "fuma/packages/репетиция-эфира/ScreenCaptureKit",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]),
        .testTarget(name: "FUMRehearsalTests", dependencies: ["FUMRehearsal"], path: "fuma/packages/репетиция-эфира/Проверки"),
        .target(name: "МодельГлифа", path: "Приложения/FUMA/Packages/МодельГлифа/Sources/FUMGlyphModel",
                swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-enable-actor-data-race-checks", "-warnings-as-errors"])]),
        .target(name: "FUMStructuringOperatorMemory", dependencies: ["МодельГлифа"],
                path: "Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemory",
                resources: [.copy("Фикстуры"), .copy("Определения")]),
        .executableTarget(name: "FUMConstructor", dependencies: ["FUMStructuringOperatorMemory"],
            path: "Инструменты/fum-konstruktor/Sources"),
        .testTarget(name: "FUMConstructorTests", dependencies: ["FUMConstructor"], path: "Инструменты/fum-konstruktor/Tests"),
        .executableTarget(name: "FUMWebKitComparison", path: "fuma/packages/браузер/WebKit"),
        .executableTarget(name: "ФоноваяКарточка", dependencies: ["ПланировщикПроцессов"], path: "Инструменты/fum-fon/Sources",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]),
        .testTarget(name: "ПроверкиФона", dependencies: ["ФоноваяКарточка"], path: "Инструменты/fum-fon/Tests"),
        .target(name: "FUMACP", path: "Инструменты/fum-acp/Sources"),
        .testTarget(name: "FUMACPTests", dependencies: ["FUMACP"], path: "Инструменты/fum-acp/Tests",
                    resources: [.copy("grok-build-acp.jsonl")]),
        .target(name: "FUMTorrentMetadata", path: "Приложения/FUMA/Привязки/libtorrent/Бенкод/Sources"),
        .testTarget(name: "FUMTorrentMetadataTests", dependencies: ["FUMTorrentMetadata"],
                    path: "Приложения/FUMA/Привязки/libtorrent/Бенкод/Tests"),
        .executableTarget(name: "FUMIntake", path: "Инструменты/fum-priyom/Sources",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]),
        .testTarget(name: "FUMIntakeTests", dependencies: ["FUMIntake"], path: "Инструменты/fum-priyom/Tests",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]),
        .plugin(name: "FUMBindings", capability: .buildTool(), dependencies: ["FUMBindingGenerator"],
                path: "Инструменты/генератор-привязок/Plugin"),
        .systemLibrary(name: "ГенераторOpenSSL", path: "Инструменты/генератор-привязок/OpenSSL",
                       providers: [.apt(["libssl-dev"])]),
        .executableTarget(name: "МашинаLinux", path: "Приложения/FUMA/Симуляторы/VZ", exclude: ["Vulkan", "Windows-ARM64.md", "Windows-ARM64-матрица-устройств.md"], swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]),
        .executableTarget(
            name: "FUMBindingGenerator",
            dependencies: [.target(name: "ГенераторOpenSSL", condition: .when(platforms: [.linux]))],
            path: "Инструменты/генератор-привязок/Sources",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
        .testTarget(
            name: "ПроверкиГенератораПривязок",
            dependencies: ["FUMBindingGenerator"],
            path: "Инструменты/генератор-привязок/Tests",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
        .target(
            name: "ПланировщикПроцессов",
            dependencies: ["FUMStructuringOperatorMemory"],
            path: "Инструменты/fum-dispetcher-processov/Sources/ПланировщикПроцессов",
            resources: [
                .copy("../../../../fuma/packages/машина/продолжить-журнал.fuma"),
                .copy("../../../../fuma/packages/машина/сверка-состава.fuma"),
                .copy("../../../../fuma/packages/машина/имя-карточки.fuma"),
                .copy("../../../../fuma/packages/типизация/развернуть-правило.fuma")
            ],
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
        .executableTarget(
            name: "ДиспетчерПроцессов",
            dependencies: ["ПланировщикПроцессов"],
            path: "Инструменты/fum-dispetcher-processov/Sources/ДиспетчерПроцессов",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
        .executableTarget(
            name: "ПодготовкаАгента",
            path: "Инструменты/fum-podgotovitj-agenta/Sources",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
        .testTarget(
            name: "ПроверкиДиспетчера",
            dependencies: ["ПланировщикПроцессов"],
            path: "Инструменты/fum-dispetcher-processov/Tests/ПроверкиДиспетчера",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
        .executableTarget(
            name: "ВремяТестовFUMA",
            path: "Инструменты/fum-vremya-testov/Sources",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
        .testTarget(
            name: "ПроверкиВремениТестов",
            dependencies: ["ВремяТестовFUMA"],
            path: "Инструменты/fum-vremya-testov/Tests",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
        .executableTarget(
            name: "ПередачаФайлов", path: "Инструменты/передача-файлов/Sources",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
        .testTarget(
            name: "ПроверкиПередачи", dependencies: ["ПередачаФайлов"], path: "Инструменты/передача-файлов/Tests",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
        .executableTarget(
            name: "kommit",
            dependencies: ["chteniyemodelikhoda", "ПланировщикПроцессов", "FUMStructuringOperatorMemory"],
            path: "Инструменты/fum-kommit/Sources/kommit",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"] + импортGit)],
            linkerSettings: [.unsafeFlags(связьGit)]
        ),
        .testTarget(
            name: "proverkikommita",
            dependencies: ["kommit"],
            path: "Инструменты/fum-kommit/Tests/proverkikommita",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"] + импортGit)],
            linkerSettings: []
        ),
        .target(
            name: "chteniyemodelikhoda",
            dependencies: ["FUMStructuringOperatorMemory"],
            path: "Инструменты/fum-modelj-khoda/Sources/chteniyemodelikhoda",
            resources: [
                .copy("../../../../fuma/packages/fiksaciya-git/имя-автора.fuma"),
                .copy("../../../../fuma/packages/типизация/развернуть-правило.fuma")
            ],
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
        .executableTarget(
            name: "modeljkhoda",
            dependencies: ["chteniyemodelikhoda"],
            path: "Инструменты/fum-modelj-khoda/Sources/modeljkhoda",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
        .testTarget(
            name: "proverkimodelikhoda",
            dependencies: ["chteniyemodelikhoda"],
            path: "Инструменты/fum-modelj-khoda/Tests/proverkimodelikhoda",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
        .systemLibrary(
            name: "СистемныеВызовы",
            path: "Инструменты/fum-otchyotyi-o-zapuskakh-proverok/native-supervisor/Sources/СистемныеВызовы"
        ),
        .target(
            name: "FUMProcessProtocol",
            path: "Инструменты/fum-otchyotyi-o-zapuskakh-proverok/native-supervisor/Sources/FUMProcessProtocol",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
        .executableTarget(
            name: "FUMProcessSupervisor",
            dependencies: ["FUMProcessProtocol", "СистемныеВызовы"],
            path: "Инструменты/fum-otchyotyi-o-zapuskakh-proverok/native-supervisor/Sources/FUMProcessSupervisor",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])],
            linkerSettings: [.linkedLibrary("swiftDarwin", .when(platforms: [.macOS]))]
        ),
        .executableTarget(
            name: "FUMProcessAnchor",
            dependencies: ["FUMProcessProtocol", "СистемныеВызовы"],
            path: "Инструменты/fum-otchyotyi-o-zapuskakh-proverok/native-supervisor/Sources/FUMProcessAnchor",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])],
            linkerSettings: [.linkedLibrary("swiftDarwin", .when(platforms: [.macOS]))]
        ),
        .executableTarget(
            name: "FUMAnchorWitness",
            dependencies: ["FUMProcessProtocol", "СистемныеВызовы"],
            path: "Инструменты/fum-otchyotyi-o-zapuskakh-proverok/native-supervisor/Sources/FUMAnchorWitness",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])],
            linkerSettings: [.linkedLibrary("swiftDarwin", .when(platforms: [.macOS]))]
        ),
        .executableTarget(
            name: "ПубликацияПапкиЖурнала",
            dependencies: ["FUMProcessProtocol", "СистемныеВызовы"],
            path: "Инструменты/fum-otchyotyi-o-zapuskakh-proverok/native-supervisor/Sources/ПубликацияПапкиЖурнала",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])],
            linkerSettings: [.linkedLibrary("swiftDarwin", .when(platforms: [.macOS]))]
        ),
        .executableTarget(
            name: "ФУМПроверкаНачальнойСреды",
            dependencies: ["СистемныеВызовы"],
            path: "Инструменты/fum-otchyotyi-o-zapuskakh-proverok/native-supervisor/Tests/ПроверкаНачальнойСреды",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors", "-parse-as-library"])],
            // C-функция принимает исходный envp. Указываем её символ обоим сборщикам SwiftPM.
            linkerSettings: [
                .unsafeFlags(
                    ["-Xlinker", "-e", "-Xlinker", "_ФУМПроверкаНачальнойСреды_main"],
                    .when(platforms: [.macOS])
                )
            ]
        ),
        .executableTarget(
            name: "ЗапускПубликатораЖурнала",
            path: "Инструменты/fum-otchyotyi-o-zapuskakh-proverok/native-supervisor/Sources/ЗапускПубликатораЖурнала",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
        .testTarget(
            name: "FUMProcessProtocolTests",
            dependencies: ["FUMProcessProtocol"],
            path: "Инструменты/fum-otchyotyi-o-zapuskakh-proverok/native-supervisor/Tests/FUMProcessProtocolTests",
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]
        ),
    ],
    swiftLanguageModes: [.v6]
)
