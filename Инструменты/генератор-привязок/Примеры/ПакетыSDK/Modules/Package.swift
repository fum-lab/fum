// swift-tools-version: 6.0
// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import PackageDescription

let package = Package(
    name: "Modules", platforms: [.macOS("27.3")],
    products: [],
    dependencies: [],
    targets: [
        .target(name: "БиблиотекаSDK", path: "Parts/Bridge/Sources"),
        .target(name: "BindARKit", dependencies: ["БиблиотекаSDK"], path: "Parts/BindARKit/Sources"),
        .target(name: "BindAccounts", dependencies: ["БиблиотекаSDK"], path: "Parts/BindAccounts/Sources"),
        .target(name: "BindAppKit", dependencies: ["БиблиотекаSDK"], path: "Parts/BindAppKit/Sources"),
        .executableTarget(name: "Probe", dependencies: ["БиблиотекаSDK", "BindARKit", "BindAccounts", "BindAppKit"], path: "Parts/Probe/Sources")
    ]
)
