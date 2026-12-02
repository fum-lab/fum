// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreBluetooth
import Foundation

extension КаталогAPI {
    mutating func б44c49733a5d0c303e0dbefc6() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreBluetooth.CBCharacteristic.isBroadcasted(CBCharacteristic)", "Bool", "{ $0.isBroadcasted } as @MainActor @Sendable (CBCharacteristic) -> Bool", { $0.isBroadcasted } as @MainActor @Sendable (CBCharacteristic) -> Bool, главныйАктор: true)
        добавить("CoreBluetooth.CBPeripheral.rssi(CBPeripheral)", "Foundation.NSNumber?", "{ $0.rssi } as @MainActor @Sendable (CBPeripheral) -> Foundation.NSNumber?", { $0.rssi } as @MainActor @Sendable (CBPeripheral) -> Foundation.NSNumber?, главныйАктор: true)
    }
}
