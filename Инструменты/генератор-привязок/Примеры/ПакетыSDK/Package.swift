// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Combined", platforms: [.macOS("27.3")],
    products: [],
    dependencies: [],
    targets: [
        .target(name: "БиблиотекаSDK", path: "Modules/Parts/Bridge/Sources"),
        .target(name: "Combined", dependencies: ["БиблиотекаSDK"], path: ".", exclude: ["Modules/Package.swift", "Modules/Parts/Bridge", "Modules/Parts/Probe", "Probe", "Modules/Parts/BindARKit/Package.swift", "Modules/Parts/BindAccounts/Package.swift", "Modules/Parts/BindAppKit/Package.swift"], sources: ["Modules/Parts/BindARKit/Sources", "Modules/Parts/BindAccounts/Sources", "Modules/Parts/BindAppKit/Sources"]),
        .executableTarget(name: "Probe", dependencies: ["БиблиотекаSDK", "Combined"], path: "Probe")
    ]
)
