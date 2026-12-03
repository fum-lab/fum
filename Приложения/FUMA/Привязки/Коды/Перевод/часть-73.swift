// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import MachO
@MainActor func часть7458(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.DYLD_BOOL.FALSE()", { DYLD_BOOL.FALSE } as @Sendable () -> DYLD_BOOL)
    } else {
        try обработать("MachO.DYLD_BOOL.FALSE()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.DYLD_BOOL.rawValue(DYLD_BOOL)", { $0.rawValue } as @Sendable (DYLD_BOOL) -> UInt32)
    } else {
        try обработать("MachO.DYLD_BOOL.rawValue(DYLD_BOOL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7461(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.DYLD_BOOL.init(rawValue:UInt32)", { DYLD_BOOL(rawValue: $0) } as @Sendable (UInt32) -> DYLD_BOOL?)
    } else {
        try обработать("MachO.DYLD_BOOL.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MachO.DYLD_BOOL.rawValue(DYLD_BOOL)", { $0.rawValue } as @Sendable (DYLD_BOOL) -> UInt32)
    } else {
        try обработать("MachO.DYLD_BOOL.rawValue(DYLD_BOOL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
