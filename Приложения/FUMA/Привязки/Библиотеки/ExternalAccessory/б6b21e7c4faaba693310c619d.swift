// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ExternalAccessory
import Foundation

extension КаталогAPI {
    mutating func б6b21e7c4faaba693310c619d() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("ExternalAccessory.EAAccessoryManager.showBluetoothAccessoryPicker(EAAccessoryManager,Foundation.NSPredicate?) async throws", "Void", "{ try await $0.showBluetoothAccessoryPicker(withNameFilter: $1) } as @MainActor @Sendable (EAAccessoryManager, Foundation.NSPredicate?) async throws -> Void", { try await $0.showBluetoothAccessoryPicker(withNameFilter: $1) } as @MainActor @Sendable (EAAccessoryManager, Foundation.NSPredicate?) async throws -> Void, главныйАктор: true)
        добавить("ExternalAccessory.EAAccessorySelectedKey() get", "String", "{ ExternalAccessory.EAAccessorySelectedKey } as @Sendable () -> String", { ExternalAccessory.EAAccessorySelectedKey } as @Sendable () -> String)
        добавить("ExternalAccessory.EAWiFiUnconfiguredAccessory.macAddress(EAWiFiUnconfiguredAccessory)", "String", "{ $0.macAddress } as @MainActor @Sendable (EAWiFiUnconfiguredAccessory) -> String", { $0.macAddress } as @MainActor @Sendable (EAWiFiUnconfiguredAccessory) -> String, главныйАктор: true)
        добавить("ExternalAccessory.EAWiFiUnconfiguredAccessory.manufacturer(EAWiFiUnconfiguredAccessory)", "String", "{ $0.manufacturer } as @MainActor @Sendable (EAWiFiUnconfiguredAccessory) -> String", { $0.manufacturer } as @MainActor @Sendable (EAWiFiUnconfiguredAccessory) -> String, главныйАктор: true)
        добавить("ExternalAccessory.EAWiFiUnconfiguredAccessory.model(EAWiFiUnconfiguredAccessory)", "String", "{ $0.model } as @MainActor @Sendable (EAWiFiUnconfiguredAccessory) -> String", { $0.model } as @MainActor @Sendable (EAWiFiUnconfiguredAccessory) -> String, главныйАктор: true)
        добавить("ExternalAccessory.EAWiFiUnconfiguredAccessory.name(EAWiFiUnconfiguredAccessory)", "String", "{ $0.name } as @MainActor @Sendable (EAWiFiUnconfiguredAccessory) -> String", { $0.name } as @MainActor @Sendable (EAWiFiUnconfiguredAccessory) -> String, главныйАктор: true)
        добавить("ExternalAccessory.EAWiFiUnconfiguredAccessory.properties(EAWiFiUnconfiguredAccessory)", "EAWiFiUnconfiguredAccessoryProperties", "{ $0.properties } as @MainActor @Sendable (EAWiFiUnconfiguredAccessory) -> EAWiFiUnconfiguredAccessoryProperties", { $0.properties } as @MainActor @Sendable (EAWiFiUnconfiguredAccessory) -> EAWiFiUnconfiguredAccessoryProperties, главныйАктор: true)
        добавить("ExternalAccessory.EAWiFiUnconfiguredAccessory.ssid(EAWiFiUnconfiguredAccessory)", "String", "{ $0.ssid } as @MainActor @Sendable (EAWiFiUnconfiguredAccessory) -> String", { $0.ssid } as @MainActor @Sendable (EAWiFiUnconfiguredAccessory) -> String, главныйАктор: true)
        добавить("ExternalAccessory.EAWiFiUnconfiguredAccessoryBrowser.unconfiguredAccessories(EAWiFiUnconfiguredAccessoryBrowser)", "Set<EAWiFiUnconfiguredAccessory>", "{ $0.unconfiguredAccessories } as @MainActor @Sendable (EAWiFiUnconfiguredAccessoryBrowser) -> Set<EAWiFiUnconfiguredAccessory>", { $0.unconfiguredAccessories } as @MainActor @Sendable (EAWiFiUnconfiguredAccessoryBrowser) -> Set<EAWiFiUnconfiguredAccessory>, главныйАктор: true)
    }
}
