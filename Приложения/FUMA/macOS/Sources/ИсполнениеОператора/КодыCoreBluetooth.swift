// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreBluetooth
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreBluetooth() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreBluetooth.CBATTError.Code.rawValue(CBATTError.Code)", "Int", "{ $0.rawValue } as @Sendable (CBATTError.Code) -> Int", { $0.rawValue } as @Sendable (CBATTError.Code) -> Int)
        добавить("CoreBluetooth.CBAttributePermissions.rawValue(CBAttributePermissions)", "UInt", "{ $0.rawValue } as @Sendable (CBAttributePermissions) -> UInt", { $0.rawValue } as @Sendable (CBAttributePermissions) -> UInt)
        добавить("CoreBluetooth.CBCentralManager.Feature.rawValue(CBCentralManager.Feature)", "UInt", "{ $0.rawValue } as @Sendable (CBCentralManager.Feature) -> UInt", { $0.rawValue } as @Sendable (CBCentralManager.Feature) -> UInt)
        добавить("CoreBluetooth.CBCharacteristicProperties.rawValue(CBCharacteristicProperties)", "UInt", "{ $0.rawValue } as @Sendable (CBCharacteristicProperties) -> UInt", { $0.rawValue } as @Sendable (CBCharacteristicProperties) -> UInt)
        добавить("CoreBluetooth.CBCharacteristicWriteType.rawValue(CBCharacteristicWriteType)", "Int", "{ $0.rawValue } as @Sendable (CBCharacteristicWriteType) -> Int", { $0.rawValue } as @Sendable (CBCharacteristicWriteType) -> Int)
        добавить("CoreBluetooth.CBConnectionEvent.rawValue(CBConnectionEvent)", "Int", "{ $0.rawValue } as @Sendable (CBConnectionEvent) -> Int", { $0.rawValue } as @Sendable (CBConnectionEvent) -> Int)
        добавить("CoreBluetooth.CBConnectionEventMatchingOption.rawValue(CBConnectionEventMatchingOption)", "String", "{ $0.rawValue } as @Sendable (CBConnectionEventMatchingOption) -> String", { $0.rawValue } as @Sendable (CBConnectionEventMatchingOption) -> String)
        добавить("CoreBluetooth.CBError.Code.rawValue(CBError.Code)", "Int", "{ $0.rawValue } as @Sendable (CBError.Code) -> Int", { $0.rawValue } as @Sendable (CBError.Code) -> Int)
        добавить("CoreBluetooth.CBManagerAuthorization.rawValue(CBManagerAuthorization)", "Int", "{ $0.rawValue } as @Sendable (CBManagerAuthorization) -> Int", { $0.rawValue } as @Sendable (CBManagerAuthorization) -> Int)
        добавить("CoreBluetooth.CBManagerState.rawValue(CBManagerState)", "Int", "{ $0.rawValue } as @Sendable (CBManagerState) -> Int", { $0.rawValue } as @Sendable (CBManagerState) -> Int)
        добавить("CoreBluetooth.CBPeripheralManagerConnectionLatency.rawValue(CBPeripheralManagerConnectionLatency)", "Int", "{ $0.rawValue } as @Sendable (CBPeripheralManagerConnectionLatency) -> Int", { $0.rawValue } as @Sendable (CBPeripheralManagerConnectionLatency) -> Int)
        добавить("CoreBluetooth.CBPeripheralState.rawValue(CBPeripheralState)", "Int", "{ $0.rawValue } as @Sendable (CBPeripheralState) -> Int", { $0.rawValue } as @Sendable (CBPeripheralState) -> Int)
    }
}
#endif
