// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreBluetooth
import Foundation
@MainActor func часть3615(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBATTError.Code.attributeNotFound()", { CBATTError.Code.attributeNotFound } as @Sendable () -> CBATTError.Code)
    } else {
        try обработать("CoreBluetooth.CBATTError.Code.attributeNotFound()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBATTError.Code.rawValue(CBATTError.Code)", { $0.rawValue } as @Sendable (CBATTError.Code) -> Int)
    } else {
        try обработать("CoreBluetooth.CBATTError.Code.rawValue(CBATTError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3618(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBATTError.Code.init(rawValue:Int)", { CBATTError.Code(rawValue: $0) } as @Sendable (Int) -> CBATTError.Code?)
    } else {
        try обработать("CoreBluetooth.CBATTError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBATTError.Code.rawValue(CBATTError.Code)", { $0.rawValue } as @Sendable (CBATTError.Code) -> Int)
    } else {
        try обработать("CoreBluetooth.CBATTError.Code.rawValue(CBATTError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3621(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBAttributePermissions.readEncryptionRequired()", { CBAttributePermissions.readEncryptionRequired } as @Sendable () -> CBAttributePermissions)
    } else {
        try обработать("CoreBluetooth.CBAttributePermissions.readEncryptionRequired()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBAttributePermissions.rawValue(CBAttributePermissions)", { $0.rawValue } as @Sendable (CBAttributePermissions) -> UInt)
    } else {
        try обработать("CoreBluetooth.CBAttributePermissions.rawValue(CBAttributePermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3624(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBAttributePermissions.init(rawValue:UInt)", { CBAttributePermissions(rawValue: $0) } as @Sendable (UInt) -> CBAttributePermissions)
    } else {
        try обработать("CoreBluetooth.CBAttributePermissions.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBAttributePermissions.rawValue(CBAttributePermissions)", { $0.rawValue } as @Sendable (CBAttributePermissions) -> UInt)
    } else {
        try обработать("CoreBluetooth.CBAttributePermissions.rawValue(CBAttributePermissions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3627(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBCentralManager.Feature.init(rawValue:UInt)", { CBCentralManager.Feature(rawValue: $0) } as @Sendable (UInt) -> CBCentralManager.Feature)
    } else {
        try обработать("CoreBluetooth.CBCentralManager.Feature.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBCentralManager.Feature.rawValue(CBCentralManager.Feature)", { $0.rawValue } as @Sendable (CBCentralManager.Feature) -> UInt)
    } else {
        try обработать("CoreBluetooth.CBCentralManager.Feature.rawValue(CBCentralManager.Feature)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3630(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBCharacteristicProperties.authenticatedSignedWrites()", { CBCharacteristicProperties.authenticatedSignedWrites } as @Sendable () -> CBCharacteristicProperties)
    } else {
        try обработать("CoreBluetooth.CBCharacteristicProperties.authenticatedSignedWrites()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBCharacteristicProperties.rawValue(CBCharacteristicProperties)", { $0.rawValue } as @Sendable (CBCharacteristicProperties) -> UInt)
    } else {
        try обработать("CoreBluetooth.CBCharacteristicProperties.rawValue(CBCharacteristicProperties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3633(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBCharacteristicProperties.init(rawValue:UInt)", { CBCharacteristicProperties(rawValue: $0) } as @Sendable (UInt) -> CBCharacteristicProperties)
    } else {
        try обработать("CoreBluetooth.CBCharacteristicProperties.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBCharacteristicProperties.rawValue(CBCharacteristicProperties)", { $0.rawValue } as @Sendable (CBCharacteristicProperties) -> UInt)
    } else {
        try обработать("CoreBluetooth.CBCharacteristicProperties.rawValue(CBCharacteristicProperties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3636(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBCharacteristicWriteType.withResponse()", { CBCharacteristicWriteType.withResponse } as @Sendable () -> CBCharacteristicWriteType)
    } else {
        try обработать("CoreBluetooth.CBCharacteristicWriteType.withResponse()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBCharacteristicWriteType.rawValue(CBCharacteristicWriteType)", { $0.rawValue } as @Sendable (CBCharacteristicWriteType) -> Int)
    } else {
        try обработать("CoreBluetooth.CBCharacteristicWriteType.rawValue(CBCharacteristicWriteType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3639(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBCharacteristicWriteType.init(rawValue:Int)", { CBCharacteristicWriteType(rawValue: $0) } as @Sendable (Int) -> CBCharacteristicWriteType?)
    } else {
        try обработать("CoreBluetooth.CBCharacteristicWriteType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBCharacteristicWriteType.rawValue(CBCharacteristicWriteType)", { $0.rawValue } as @Sendable (CBCharacteristicWriteType) -> Int)
    } else {
        try обработать("CoreBluetooth.CBCharacteristicWriteType.rawValue(CBCharacteristicWriteType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3642(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBConnectionEvent.peerConnected()", { CBConnectionEvent.peerConnected } as @Sendable () -> CBConnectionEvent)
    } else {
        try обработать("CoreBluetooth.CBConnectionEvent.peerConnected()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBConnectionEvent.rawValue(CBConnectionEvent)", { $0.rawValue } as @Sendable (CBConnectionEvent) -> Int)
    } else {
        try обработать("CoreBluetooth.CBConnectionEvent.rawValue(CBConnectionEvent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3645(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBConnectionEvent.init(rawValue:Int)", { CBConnectionEvent(rawValue: $0) } as @Sendable (Int) -> CBConnectionEvent?)
    } else {
        try обработать("CoreBluetooth.CBConnectionEvent.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBConnectionEvent.rawValue(CBConnectionEvent)", { $0.rawValue } as @Sendable (CBConnectionEvent) -> Int)
    } else {
        try обработать("CoreBluetooth.CBConnectionEvent.rawValue(CBConnectionEvent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3648(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBError.Code.alreadyAdvertising()", { CBError.Code.alreadyAdvertising } as @Sendable () -> CBError.Code)
    } else {
        try обработать("CoreBluetooth.CBError.Code.alreadyAdvertising()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBError.Code.rawValue(CBError.Code)", { $0.rawValue } as @Sendable (CBError.Code) -> Int)
    } else {
        try обработать("CoreBluetooth.CBError.Code.rawValue(CBError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3651(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBError.Code.init(rawValue:Int)", { CBError.Code(rawValue: $0) } as @Sendable (Int) -> CBError.Code?)
    } else {
        try обработать("CoreBluetooth.CBError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBError.Code.rawValue(CBError.Code)", { $0.rawValue } as @Sendable (CBError.Code) -> Int)
    } else {
        try обработать("CoreBluetooth.CBError.Code.rawValue(CBError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3654(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBManagerAuthorization.allowedAlways()", { CBManagerAuthorization.allowedAlways } as @Sendable () -> CBManagerAuthorization)
    } else {
        try обработать("CoreBluetooth.CBManagerAuthorization.allowedAlways()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBManagerAuthorization.rawValue(CBManagerAuthorization)", { $0.rawValue } as @Sendable (CBManagerAuthorization) -> Int)
    } else {
        try обработать("CoreBluetooth.CBManagerAuthorization.rawValue(CBManagerAuthorization)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3657(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBManagerAuthorization.init(rawValue:Int)", { CBManagerAuthorization(rawValue: $0) } as @Sendable (Int) -> CBManagerAuthorization?)
    } else {
        try обработать("CoreBluetooth.CBManagerAuthorization.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBManagerAuthorization.rawValue(CBManagerAuthorization)", { $0.rawValue } as @Sendable (CBManagerAuthorization) -> Int)
    } else {
        try обработать("CoreBluetooth.CBManagerAuthorization.rawValue(CBManagerAuthorization)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3660(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBManagerState.poweredOff()", { CBManagerState.poweredOff } as @Sendable () -> CBManagerState)
    } else {
        try обработать("CoreBluetooth.CBManagerState.poweredOff()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBManagerState.rawValue(CBManagerState)", { $0.rawValue } as @Sendable (CBManagerState) -> Int)
    } else {
        try обработать("CoreBluetooth.CBManagerState.rawValue(CBManagerState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3663(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBManagerState.init(rawValue:Int)", { CBManagerState(rawValue: $0) } as @Sendable (Int) -> CBManagerState?)
    } else {
        try обработать("CoreBluetooth.CBManagerState.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBManagerState.rawValue(CBManagerState)", { $0.rawValue } as @Sendable (CBManagerState) -> Int)
    } else {
        try обработать("CoreBluetooth.CBManagerState.rawValue(CBManagerState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3666(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBPeripheralManagerConnectionLatency.high()", { CBPeripheralManagerConnectionLatency.high } as @Sendable () -> CBPeripheralManagerConnectionLatency)
    } else {
        try обработать("CoreBluetooth.CBPeripheralManagerConnectionLatency.high()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBPeripheralManagerConnectionLatency.rawValue(CBPeripheralManagerConnectionLatency)", { $0.rawValue } as @Sendable (CBPeripheralManagerConnectionLatency) -> Int)
    } else {
        try обработать("CoreBluetooth.CBPeripheralManagerConnectionLatency.rawValue(CBPeripheralManagerConnectionLatency)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3669(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBPeripheralManagerConnectionLatency.init(rawValue:Int)", { CBPeripheralManagerConnectionLatency(rawValue: $0) } as @Sendable (Int) -> CBPeripheralManagerConnectionLatency?)
    } else {
        try обработать("CoreBluetooth.CBPeripheralManagerConnectionLatency.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBPeripheralManagerConnectionLatency.rawValue(CBPeripheralManagerConnectionLatency)", { $0.rawValue } as @Sendable (CBPeripheralManagerConnectionLatency) -> Int)
    } else {
        try обработать("CoreBluetooth.CBPeripheralManagerConnectionLatency.rawValue(CBPeripheralManagerConnectionLatency)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3672(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBPeripheralState.connected()", { CBPeripheralState.connected } as @Sendable () -> CBPeripheralState)
    } else {
        try обработать("CoreBluetooth.CBPeripheralState.connected()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBPeripheralState.rawValue(CBPeripheralState)", { $0.rawValue } as @Sendable (CBPeripheralState) -> Int)
    } else {
        try обработать("CoreBluetooth.CBPeripheralState.rawValue(CBPeripheralState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3675(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBPeripheralState.init(rawValue:Int)", { CBPeripheralState(rawValue: $0) } as @Sendable (Int) -> CBPeripheralState?)
    } else {
        try обработать("CoreBluetooth.CBPeripheralState.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreBluetooth.CBPeripheralState.rawValue(CBPeripheralState)", { $0.rawValue } as @Sendable (CBPeripheralState) -> Int)
    } else {
        try обработать("CoreBluetooth.CBPeripheralState.rawValue(CBPeripheralState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
