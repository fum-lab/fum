// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AccessorySetupKit
import CoreBluetooth
import Foundation

extension КаталогAPI {
    mutating func бf891784bd7df834c7f102f12() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AccessorySetupKit.ASDiscoveryDescriptor.bluetoothServiceUUID(ASDiscoveryDescriptor)", "CoreBluetooth.CBUUID?", "{ $0.bluetoothServiceUUID } as @MainActor @Sendable (ASDiscoveryDescriptor) -> CoreBluetooth.CBUUID?", { $0.bluetoothServiceUUID } as @MainActor @Sendable (ASDiscoveryDescriptor) -> CoreBluetooth.CBUUID?, зависимости: ["CoreBluetooth"], главныйАктор: true)
        добавитьИзменение("AccessorySetupKit.ASDiscoveryDescriptor.bluetoothServiceUUID(ASDiscoveryDescriptor,CoreBluetooth.CBUUID?) set", "Void", "{ $0.bluetoothServiceUUID = $1 } as @MainActor @Sendable (inout ASDiscoveryDescriptor, CoreBluetooth.CBUUID?) -> Void", { $0.bluetoothServiceUUID = $1 } as @MainActor @Sendable (inout ASDiscoveryDescriptor, CoreBluetooth.CBUUID?) -> Void, зависимости: ["CoreBluetooth"], главныйАктор: true)
    }
}
