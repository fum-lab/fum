// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import IOBluetoothUI
@MainActor func часть10725(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOBluetoothUI.BluetoothKeyboardReturnType.init(rawValue:UInt32)", { BluetoothKeyboardReturnType(rawValue: $0) } as @Sendable (UInt32) -> BluetoothKeyboardReturnType)
    } else {
        try обработать("IOBluetoothUI.BluetoothKeyboardReturnType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOBluetoothUI.BluetoothKeyboardReturnType.rawValue(BluetoothKeyboardReturnType)", { $0.rawValue } as @Sendable (BluetoothKeyboardReturnType) -> UInt32)
    } else {
        try обработать("IOBluetoothUI.BluetoothKeyboardReturnType.rawValue(BluetoothKeyboardReturnType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
