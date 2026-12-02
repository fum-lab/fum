// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreBluetooth
import Foundation

extension КаталогAPI {
    mutating func б392a3a12e27870f47cebc896() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreBluetooth.CBMutableCharacteristic.init(type:CBUUID,properties:CBCharacteristicProperties,value:Foundation.Data?,permissions:CBAttributePermissions)", "CBMutableCharacteristic", "{ CBMutableCharacteristic(type: $0, properties: $1, value: $2, permissions: $3) } as @MainActor @Sendable (CBUUID, CBCharacteristicProperties, Foundation.Data?, CBAttributePermissions) -> CBMutableCharacteristic", { CBMutableCharacteristic(type: $0, properties: $1, value: $2, permissions: $3) } as @MainActor @Sendable (CBUUID, CBCharacteristicProperties, Foundation.Data?, CBAttributePermissions) -> CBMutableCharacteristic, главныйАктор: true)
        добавить("CoreBluetooth.CBMutableService.init(type:CBUUID,primary:Bool)", "CBMutableService", "{ CBMutableService(type: $0, primary: $1) } as @MainActor @Sendable (CBUUID, Bool) -> CBMutableService", { CBMutableService(type: $0, primary: $1) } as @MainActor @Sendable (CBUUID, Bool) -> CBMutableService, главныйАктор: true)
    }
}
