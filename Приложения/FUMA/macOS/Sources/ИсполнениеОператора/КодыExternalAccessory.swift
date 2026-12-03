// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import ExternalAccessory
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыExternalAccessory() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("ExternalAccessory.EABluetoothAccessoryPickerError.Code.rawValue(EABluetoothAccessoryPickerError.Code)", "Int", "{ $0.rawValue } as @Sendable (EABluetoothAccessoryPickerError.Code) -> Int", { $0.rawValue } as @Sendable (EABluetoothAccessoryPickerError.Code) -> Int)
        добавить("ExternalAccessory.EAWiFiUnconfiguredAccessoryBrowserState.rawValue(EAWiFiUnconfiguredAccessoryBrowserState)", "Int", "{ $0.rawValue } as @Sendable (EAWiFiUnconfiguredAccessoryBrowserState) -> Int", { $0.rawValue } as @Sendable (EAWiFiUnconfiguredAccessoryBrowserState) -> Int)
        добавить("ExternalAccessory.EAWiFiUnconfiguredAccessoryConfigurationStatus.rawValue(EAWiFiUnconfiguredAccessoryConfigurationStatus)", "Int", "{ $0.rawValue } as @Sendable (EAWiFiUnconfiguredAccessoryConfigurationStatus) -> Int", { $0.rawValue } as @Sendable (EAWiFiUnconfiguredAccessoryConfigurationStatus) -> Int)
        добавить("ExternalAccessory.EAWiFiUnconfiguredAccessoryProperties.rawValue(EAWiFiUnconfiguredAccessoryProperties)", "UInt", "{ $0.rawValue } as @Sendable (EAWiFiUnconfiguredAccessoryProperties) -> UInt", { $0.rawValue } as @Sendable (EAWiFiUnconfiguredAccessoryProperties) -> UInt)
    }
}
#endif
