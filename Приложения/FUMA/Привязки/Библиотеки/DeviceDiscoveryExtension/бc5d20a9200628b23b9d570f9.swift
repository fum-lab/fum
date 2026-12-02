// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import DeviceDiscoveryExtension
import Foundation
import Network

extension КаталогAPI {
    mutating func бc5d20a9200628b23b9d570f9() {
        часть0()
    }

    private mutating func часть0() {
        добавить("DeviceDiscoveryExtension.DDDevice.networkEndpoint(DDDevice)", "Network.NWEndpoint?", "{ $0.networkEndpoint } as @MainActor @Sendable (DDDevice) -> Network.NWEndpoint?", { $0.networkEndpoint } as @MainActor @Sendable (DDDevice) -> Network.NWEndpoint?, зависимости: ["Network"], главныйАктор: true)
        добавитьИзменение("DeviceDiscoveryExtension.DDDevice.networkEndpoint(DDDevice,Network.NWEndpoint?) set", "Void", "{ $0.networkEndpoint = $1 } as @MainActor @Sendable (inout DDDevice, Network.NWEndpoint?) -> Void", { $0.networkEndpoint = $1 } as @MainActor @Sendable (inout DDDevice, Network.NWEndpoint?) -> Void, зависимости: ["Network"], главныйАктор: true)
        добавить("DeviceDiscoveryExtension.DDDevice.txtRecord(DDDevice)", "Network.NWTXTRecord?", "{ $0.txtRecord } as @MainActor @Sendable (DDDevice) -> Network.NWTXTRecord?", { $0.txtRecord } as @MainActor @Sendable (DDDevice) -> Network.NWTXTRecord?, зависимости: ["Network"], главныйАктор: true)
        добавитьИзменение("DeviceDiscoveryExtension.DDDevice.txtRecord(DDDevice,Network.NWTXTRecord?) set", "Void", "{ $0.txtRecord = $1 } as @MainActor @Sendable (inout DDDevice, Network.NWTXTRecord?) -> Void", { $0.txtRecord = $1 } as @MainActor @Sendable (inout DDDevice, Network.NWTXTRecord?) -> Void, зависимости: ["Network"], главныйАктор: true)
    }
}
