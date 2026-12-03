// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import os
@MainActor func часть17178(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "os.OSAllocatedUnfairLockFlags.adaptiveSpin()", { OSAllocatedUnfairLockFlags.adaptiveSpin } as @MainActor @Sendable () -> OSAllocatedUnfairLockFlags)
    } else {
        try обработать("os.OSAllocatedUnfairLockFlags.adaptiveSpin()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "os.OSAllocatedUnfairLockFlags.rawValue(OSAllocatedUnfairLockFlags)", { $0.rawValue } as @MainActor @Sendable (OSAllocatedUnfairLockFlags) -> UInt32)
    } else {
        try обработать("os.OSAllocatedUnfairLockFlags.rawValue(OSAllocatedUnfairLockFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17181(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "os.OSAllocatedUnfairLockFlags.init(rawValue:UInt32)", { OSAllocatedUnfairLockFlags(rawValue: $0) } as @MainActor @Sendable (UInt32) -> OSAllocatedUnfairLockFlags)
    } else {
        try обработать("os.OSAllocatedUnfairLockFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "os.OSAllocatedUnfairLockFlags.rawValue(OSAllocatedUnfairLockFlags)", { $0.rawValue } as @MainActor @Sendable (OSAllocatedUnfairLockFlags) -> UInt32)
    } else {
        try обработать("os.OSAllocatedUnfairLockFlags.rawValue(OSAllocatedUnfairLockFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17184(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "os.OSLogType.debug()", { OSLogType.debug } as @Sendable () -> OSLogType)
    } else {
        try обработать("os.OSLogType.debug()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "os.OSLogType.rawValue(OSLogType)", { $0.rawValue } as @Sendable (OSLogType) -> UInt8)
    } else {
        try обработать("os.OSLogType.rawValue(OSLogType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17187(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "os.OSLogType.init(rawValue:UInt8)", { OSLogType(rawValue: $0) } as @Sendable (UInt8) -> OSLogType)
    } else {
        try обработать("os.OSLogType.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "os.OSLogType.rawValue(OSLogType)", { $0.rawValue } as @Sendable (OSLogType) -> UInt8)
    } else {
        try обработать("os.OSLogType.rawValue(OSLogType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17190(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "os.OSSignpostType.begin()", { OSSignpostType.begin } as @Sendable () -> OSSignpostType)
    } else {
        try обработать("os.OSSignpostType.begin()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "os.OSSignpostType.rawValue(OSSignpostType)", { $0.rawValue } as @Sendable (OSSignpostType) -> UInt8)
    } else {
        try обработать("os.OSSignpostType.rawValue(OSSignpostType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17193(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "os.OSSignpostType.init(rawValue:UInt8)", { OSSignpostType(rawValue: $0) } as @Sendable (UInt8) -> OSSignpostType)
    } else {
        try обработать("os.OSSignpostType.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "os.OSSignpostType.rawValue(OSSignpostType)", { $0.rawValue } as @Sendable (OSSignpostType) -> UInt8)
    } else {
        try обработать("os.OSSignpostType.rawValue(OSSignpostType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
