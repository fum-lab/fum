// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreBluetooth
import Foundation

extension КаталогAPI {
    mutating func б19ba9341ed8eeb1d55320cf4() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreBluetooth.CBCentralManager.Feature.extendedScanAndConnect()", "CBCentralManager.Feature", "{ CBCentralManager.Feature.extendedScanAndConnect } as @Sendable () -> CBCentralManager.Feature", { CBCentralManager.Feature.extendedScanAndConnect } as @Sendable () -> CBCentralManager.Feature)
        добавить("CoreBluetooth.CBCentralManager.supports(CBCentralManager.Feature)", "Bool", "{ CBCentralManager.supports($0) } as @Sendable (CBCentralManager.Feature) -> Bool", { CBCentralManager.supports($0) } as @Sendable (CBCentralManager.Feature) -> Bool)
        добавить("CoreBluetooth.CBCentralManagerOptionDeviceAccessForMedia() get", "String", "{ CoreBluetooth.CBCentralManagerOptionDeviceAccessForMedia } as @Sendable () -> String", { CoreBluetooth.CBCentralManagerOptionDeviceAccessForMedia } as @Sendable () -> String)
        добавить("CoreBluetooth.CBConnectPeripheralOptionEnableTransportBridgingKey() get", "String", "{ CoreBluetooth.CBConnectPeripheralOptionEnableTransportBridgingKey } as @Sendable () -> String", { CoreBluetooth.CBConnectPeripheralOptionEnableTransportBridgingKey } as @Sendable () -> String)
        добавить("CoreBluetooth.CBConnectPeripheralOptionRequiresANCS() get", "String", "{ CoreBluetooth.CBConnectPeripheralOptionRequiresANCS } as @Sendable () -> String", { CoreBluetooth.CBConnectPeripheralOptionRequiresANCS } as @Sendable () -> String)
        добавить("CoreBluetooth.CBConnectionEventMatchingOption.peripheralUUIDs()", "CBConnectionEventMatchingOption", "{ CBConnectionEventMatchingOption.peripheralUUIDs } as @Sendable () -> CBConnectionEventMatchingOption", { CBConnectionEventMatchingOption.peripheralUUIDs } as @Sendable () -> CBConnectionEventMatchingOption)
        добавить("CoreBluetooth.CBConnectionEventMatchingOption.serviceUUIDs()", "CBConnectionEventMatchingOption", "{ CBConnectionEventMatchingOption.serviceUUIDs } as @Sendable () -> CBConnectionEventMatchingOption", { CBConnectionEventMatchingOption.serviceUUIDs } as @Sendable () -> CBConnectionEventMatchingOption)
        добавить("CoreBluetooth.CBPeripheral.ancsAuthorized(CBPeripheral)", "Bool", "{ $0.ancsAuthorized } as @MainActor @Sendable (CBPeripheral) -> Bool", { $0.ancsAuthorized } as @MainActor @Sendable (CBPeripheral) -> Bool, главныйАктор: true)
    }
}
