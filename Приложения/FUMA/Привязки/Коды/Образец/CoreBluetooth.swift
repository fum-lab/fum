// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreBluetooth
import Foundation

@MainActor func примерCoreBluetooth(_ значения: inout [String: String]) {
    значения["CoreBluetooth.CBATTError.Code.init(rawValue:Int)"] = String(CBATTError.Code.attributeNotFound.rawValue as Int)
    значения["CoreBluetooth.CBAttributePermissions.init(rawValue:UInt)"] = String(CBAttributePermissions.readEncryptionRequired.rawValue as UInt)
    значения["CoreBluetooth.CBCentralManager.Feature.init(rawValue:UInt)"] = подобрать { (n: UInt) -> UInt? in CBCentralManager.Feature(rawValue: n).rawValue }
    значения["CoreBluetooth.CBCharacteristicProperties.init(rawValue:UInt)"] = String(CBCharacteristicProperties.authenticatedSignedWrites.rawValue as UInt)
    значения["CoreBluetooth.CBCharacteristicWriteType.init(rawValue:Int)"] = String(CBCharacteristicWriteType.withResponse.rawValue as Int)
    значения["CoreBluetooth.CBConnectionEvent.init(rawValue:Int)"] = String(CBConnectionEvent.peerConnected.rawValue as Int)
    значения["CoreBluetooth.CBConnectionEventMatchingOption.init(rawValue:String)"] = подобрать { (n: String) -> String? in CBConnectionEventMatchingOption(rawValue: n).rawValue }
    значения["CoreBluetooth.CBError.Code.init(rawValue:Int)"] = String(CBError.Code.alreadyAdvertising.rawValue as Int)
    значения["CoreBluetooth.CBManagerAuthorization.init(rawValue:Int)"] = String(CBManagerAuthorization.allowedAlways.rawValue as Int)
    значения["CoreBluetooth.CBManagerState.init(rawValue:Int)"] = String(CBManagerState.poweredOff.rawValue as Int)
    значения["CoreBluetooth.CBPeripheralManagerConnectionLatency.init(rawValue:Int)"] = String(CBPeripheralManagerConnectionLatency.high.rawValue as Int)
    значения["CoreBluetooth.CBPeripheralState.init(rawValue:Int)"] = String(CBPeripheralState.connected.rawValue as Int)
}
