// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import libkern
@MainActor func часть19572(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "libkern.OSThermalPressureLevel.init(rawValue:UInt32)", { OSThermalPressureLevel(rawValue: $0) } as @Sendable (UInt32) -> OSThermalPressureLevel)
    } else {
        try обработать("libkern.OSThermalPressureLevel.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "libkern.OSThermalPressureLevel.rawValue(OSThermalPressureLevel)", { $0.rawValue } as @Sendable (OSThermalPressureLevel) -> UInt32)
    } else {
        try обработать("libkern.OSThermalPressureLevel.rawValue(OSThermalPressureLevel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
