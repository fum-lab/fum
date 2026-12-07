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
    .target(
      name: "FUMStructuringOperatorMemory",
      dependencies: [.product(name: "МодельГлифа", package: "МодельГлифа")],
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
      swiftSettings: [.unsafeFlags(["-parse-as-library"])]
    ),
    .testTarget(
      name: "FUMStructuringOperatorMemoryTests",
      dependencies: ["FUMStructuringOperatorMemory"],
      path: "Tests/FUMStructuringOperatorMemoryTests"
    ),
  ]
)
