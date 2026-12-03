// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import XPC
@MainActor func часть16872(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "XPC.XPCListener.InitializationOptions.inactive()", { XPCListener.InitializationOptions.inactive } as @Sendable () -> XPCListener.InitializationOptions)
    } else {
        try обработать("XPC.XPCListener.InitializationOptions.inactive()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "XPC.XPCListener.InitializationOptions.rawValue(XPCListener.InitializationOptions)", { $0.rawValue } as @Sendable (XPCListener.InitializationOptions) -> UInt64)
    } else {
        try обработать("XPC.XPCListener.InitializationOptions.rawValue(XPCListener.InitializationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16875(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "XPC.XPCListener.InitializationOptions.init(rawValue:UInt64)", { XPCListener.InitializationOptions(rawValue: $0) } as @Sendable (UInt64) -> XPCListener.InitializationOptions)
    } else {
        try обработать("XPC.XPCListener.InitializationOptions.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "XPC.XPCListener.InitializationOptions.rawValue(XPCListener.InitializationOptions)", { $0.rawValue } as @Sendable (XPCListener.InitializationOptions) -> UInt64)
    } else {
        try обработать("XPC.XPCListener.InitializationOptions.rawValue(XPCListener.InitializationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16878(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "XPC.XPCSession.InitializationOptions.inactive()", { XPCSession.InitializationOptions.inactive } as @Sendable () -> XPCSession.InitializationOptions)
    } else {
        try обработать("XPC.XPCSession.InitializationOptions.inactive()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "XPC.XPCSession.InitializationOptions.rawValue(XPCSession.InitializationOptions)", { $0.rawValue } as @Sendable (XPCSession.InitializationOptions) -> UInt64)
    } else {
        try обработать("XPC.XPCSession.InitializationOptions.rawValue(XPCSession.InitializationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16881(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "XPC.XPCSession.InitializationOptions.init(rawValue:UInt64)", { XPCSession.InitializationOptions(rawValue: $0) } as @Sendable (UInt64) -> XPCSession.InitializationOptions)
    } else {
        try обработать("XPC.XPCSession.InitializationOptions.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "XPC.XPCSession.InitializationOptions.rawValue(XPCSession.InitializationOptions)", { $0.rawValue } as @Sendable (XPCSession.InitializationOptions) -> UInt64)
    } else {
        try обработать("XPC.XPCSession.InitializationOptions.rawValue(XPCSession.InitializationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
