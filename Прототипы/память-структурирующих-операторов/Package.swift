// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "FUMStructuringOperatorMemory",
  platforms: [
    .macOS(.v14)
  ],
  products: [
    .library(
      name: "FUMStructuringOperatorMemory",
      targets: ["FUMStructuringOperatorMemory"]
    ),
    .executable(
      name: "FUMStructuringOperatorMemoryProbe",
      targets: ["FUMStructuringOperatorMemoryProbe"]
    ),
  ],
  dependencies: [
    .package(name: "МодельГлифа", path: "../../Приложения/FUMA/Packages/МодельГлифа"),
  ],
  targets: [
    .systemLibrary(name: "CLinuxGraph", pkgConfig: "libcrypto", providers: [.apt(["libssl-dev"])]),
    .systemLibrary(name: "CWindowsGraph"),
    .target(
      name: "FUMStructuringOperatorMemory",
      dependencies: [
        .product(name: "МодельГлифа", package: "МодельГлифа"),
        .target(name: "CLinuxGraph", condition: .when(platforms: [.linux])),
        .target(name: "CWindowsGraph", condition: .when(platforms: [.windows])),
      ],
      path: "Sources/FUMStructuringOperatorMemory",
      resources: [
        .copy("Фикстуры"),
        .copy("Определения"),
      ]
    ),
    .executableTarget(
      name: "FUMStructuringOperatorMemoryProbe",
      dependencies: ["FUMStructuringOperatorMemory"],
      path: "Sources/FUMStructuringOperatorMemoryProbe",
      resources: [
        .copy("тип-бинарной-операции.fuma"),
        .copy("допуск-операндов.fuma"),
        .copy("тип-ветвей.fuma"),
        .copy("совместимость-индекса-пути.fuma"),
      ],
      swiftSettings: [.unsafeFlags(["-parse-as-library"])]
    ),
    .testTarget(
      name: "FUMStructuringOperatorMemoryTests",
      dependencies: ["FUMStructuringOperatorMemory"],
      path: "Tests/FUMStructuringOperatorMemoryTests"
    ),
  ]
)
