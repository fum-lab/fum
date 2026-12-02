// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import DeviceDiscoveryExtension
import Foundation
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func б7aed95cc9656fdd1621f0373() {
        часть0()
    }

    private mutating func часть0() {
        добавить("DeviceDiscoveryExtension.DDDevice.init(displayName:String,category:DDDevice.Category,protocolType:UniformTypeIdentifiers.UTType,identifier:String)", "DDDevice", "{ DDDevice(displayName: $0, category: $1, protocolType: $2, identifier: $3) } as @MainActor @Sendable (String, DDDevice.Category, UniformTypeIdentifiers.UTType, String) -> DDDevice", { DDDevice(displayName: $0, category: $1, protocolType: $2, identifier: $3) } as @MainActor @Sendable (String, DDDevice.Category, UniformTypeIdentifiers.UTType, String) -> DDDevice, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавить("DeviceDiscoveryExtension.DDDevice.protocolType(DDDevice)", "UniformTypeIdentifiers.UTType", "{ $0.protocolType } as @MainActor @Sendable (DDDevice) -> UniformTypeIdentifiers.UTType", { $0.protocolType } as @MainActor @Sendable (DDDevice) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
        добавитьИзменение("DeviceDiscoveryExtension.DDDevice.protocolType(DDDevice,UniformTypeIdentifiers.UTType) set", "Void", "{ $0.protocolType = $1 } as @MainActor @Sendable (inout DDDevice, UniformTypeIdentifiers.UTType) -> Void", { $0.protocolType = $1 } as @MainActor @Sendable (inout DDDevice, UniformTypeIdentifiers.UTType) -> Void, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
