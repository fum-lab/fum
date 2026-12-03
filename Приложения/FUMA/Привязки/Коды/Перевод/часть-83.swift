// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import FFI
import Foundation
@MainActor func часть6735(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FFI.ffi_abi.init(rawValue:UInt32)", { ffi_abi(rawValue: $0) } as @Sendable (UInt32) -> ffi_abi)
    } else {
        try обработать("FFI.ffi_abi.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FFI.ffi_abi.rawValue(ffi_abi)", { $0.rawValue } as @Sendable (ffi_abi) -> UInt32)
    } else {
        try обработать("FFI.ffi_abi.rawValue(ffi_abi)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6738(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FFI.ffi_status.init(rawValue:UInt32)", { ffi_status(rawValue: $0) } as @Sendable (UInt32) -> ffi_status)
    } else {
        try обработать("FFI.ffi_status.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FFI.ffi_status.rawValue(ffi_status)", { $0.rawValue } as @Sendable (ffi_status) -> UInt32)
    } else {
        try обработать("FFI.ffi_status.rawValue(ffi_status)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
