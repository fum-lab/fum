// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import DeviceDiscoveryExtension
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыDeviceDiscoveryExtension() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("DeviceDiscoveryExtension.DDDevice.Category.rawValue(DDDevice.Category)", "Int", "{ $0.rawValue } as @Sendable (DDDevice.Category) -> Int", { $0.rawValue } as @Sendable (DDDevice.Category) -> Int)
        добавить("DeviceDiscoveryExtension.DDDevice.MediaPlaybackState.rawValue(DDDevice.MediaPlaybackState)", "Int", "{ $0.rawValue } as @Sendable (DDDevice.MediaPlaybackState) -> Int", { $0.rawValue } as @Sendable (DDDevice.MediaPlaybackState) -> Int)
        добавить("DeviceDiscoveryExtension.DDDevice.WiFiAwareServiceRole.rawValue(DDDevice.WiFiAwareServiceRole)", "Int", "{ $0.rawValue } as @Sendable (DDDevice.WiFiAwareServiceRole) -> Int", { $0.rawValue } as @Sendable (DDDevice.WiFiAwareServiceRole) -> Int)
        добавить("DeviceDiscoveryExtension.DDDeviceEvent.EventType.rawValue(DDDeviceEvent.EventType)", "Int", "{ $0.rawValue } as @Sendable (DDDeviceEvent.EventType) -> Int", { $0.rawValue } as @Sendable (DDDeviceEvent.EventType) -> Int)
        добавить("DeviceDiscoveryExtension.DDDeviceProtocolString.rawValue(DDDeviceProtocolString)", "String", "{ $0.rawValue } as @Sendable (DDDeviceProtocolString) -> String", { $0.rawValue } as @Sendable (DDDeviceProtocolString) -> String)
        добавить("DeviceDiscoveryExtension.DDDeviceState.rawValue(DDDeviceState)", "Int", "{ $0.rawValue } as @Sendable (DDDeviceState) -> Int", { $0.rawValue } as @Sendable (DDDeviceState) -> Int)
        добавить("DeviceDiscoveryExtension.DDDeviceSupports.rawValue(DDDeviceSupports)", "UInt", "{ $0.rawValue } as @Sendable (DDDeviceSupports) -> UInt", { $0.rawValue } as @Sendable (DDDeviceSupports) -> UInt)
        добавить("DeviceDiscoveryExtension.DDError.Code.rawValue(DDError.Code)", "Int", "{ $0.rawValue } as @Sendable (DDError.Code) -> Int", { $0.rawValue } as @Sendable (DDError.Code) -> Int)
    }
}
#endif
