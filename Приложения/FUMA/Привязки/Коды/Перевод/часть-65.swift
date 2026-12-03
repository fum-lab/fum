// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import IOUSBHost
@MainActor func часть6981(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostAbortOption.asynchronous()", { IOUSBHostAbortOption.asynchronous } as @Sendable () -> IOUSBHostAbortOption)
    } else {
        try обработать("IOUSBHost.IOUSBHostAbortOption.asynchronous()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostAbortOption.rawValue(IOUSBHostAbortOption)", { $0.rawValue } as @Sendable (IOUSBHostAbortOption) -> UInt)
    } else {
        try обработать("IOUSBHost.IOUSBHostAbortOption.rawValue(IOUSBHostAbortOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6984(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostAbortOption.init(rawValue:UInt)", { IOUSBHostAbortOption(rawValue: $0) } as @Sendable (UInt) -> IOUSBHostAbortOption?)
    } else {
        try обработать("IOUSBHost.IOUSBHostAbortOption.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostAbortOption.rawValue(IOUSBHostAbortOption)", { $0.rawValue } as @Sendable (IOUSBHostAbortOption) -> UInt)
    } else {
        try обработать("IOUSBHost.IOUSBHostAbortOption.rawValue(IOUSBHostAbortOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6987(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostIsochronousTransactionOptions.wrap()", { IOUSBHostIsochronousTransactionOptions.wrap } as @Sendable () -> IOUSBHostIsochronousTransactionOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostIsochronousTransactionOptions.wrap()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostIsochronousTransactionOptions.rawValue(IOUSBHostIsochronousTransactionOptions)", { $0.rawValue } as @Sendable (IOUSBHostIsochronousTransactionOptions) -> UInt32)
    } else {
        try обработать("IOUSBHost.IOUSBHostIsochronousTransactionOptions.rawValue(IOUSBHostIsochronousTransactionOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6990(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostIsochronousTransactionOptions.init(rawValue:UInt32)", { IOUSBHostIsochronousTransactionOptions(rawValue: $0) } as @Sendable (UInt32) -> IOUSBHostIsochronousTransactionOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostIsochronousTransactionOptions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostIsochronousTransactionOptions.rawValue(IOUSBHostIsochronousTransactionOptions)", { $0.rawValue } as @Sendable (IOUSBHostIsochronousTransactionOptions) -> UInt32)
    } else {
        try обработать("IOUSBHost.IOUSBHostIsochronousTransactionOptions.rawValue(IOUSBHostIsochronousTransactionOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6993(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostIsochronousTransferOptions.init(rawValue:UInt32)", { IOUSBHostIsochronousTransferOptions(rawValue: $0) } as @Sendable (UInt32) -> IOUSBHostIsochronousTransferOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostIsochronousTransferOptions.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostIsochronousTransferOptions.rawValue(IOUSBHostIsochronousTransferOptions)", { $0.rawValue } as @Sendable (IOUSBHostIsochronousTransferOptions) -> UInt32)
    } else {
        try обработать("IOUSBHost.IOUSBHostIsochronousTransferOptions.rawValue(IOUSBHostIsochronousTransferOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6996(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectDataOptions.kernelUserShared()", { IOUSBHostObjectDataOptions.kernelUserShared } as @Sendable () -> IOUSBHostObjectDataOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectDataOptions.kernelUserShared()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectDataOptions.rawValue(IOUSBHostObjectDataOptions)", { $0.rawValue } as @Sendable (IOUSBHostObjectDataOptions) -> UInt)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectDataOptions.rawValue(IOUSBHostObjectDataOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6999(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectDataOptions.init(rawValue:UInt)", { IOUSBHostObjectDataOptions(rawValue: $0) } as @Sendable (UInt) -> IOUSBHostObjectDataOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectDataOptions.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectDataOptions.rawValue(IOUSBHostObjectDataOptions)", { $0.rawValue } as @Sendable (IOUSBHostObjectDataOptions) -> UInt)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectDataOptions.rawValue(IOUSBHostObjectDataOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7002(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectDestroyOptions.deviceSurrender()", { IOUSBHostObjectDestroyOptions.deviceSurrender } as @Sendable () -> IOUSBHostObjectDestroyOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectDestroyOptions.deviceSurrender()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectDestroyOptions.rawValue(IOUSBHostObjectDestroyOptions)", { $0.rawValue } as @Sendable (IOUSBHostObjectDestroyOptions) -> UInt)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectDestroyOptions.rawValue(IOUSBHostObjectDestroyOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7005(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectDestroyOptions.init(rawValue:UInt)", { IOUSBHostObjectDestroyOptions(rawValue: $0) } as @Sendable (UInt) -> IOUSBHostObjectDestroyOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectDestroyOptions.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectDestroyOptions.rawValue(IOUSBHostObjectDestroyOptions)", { $0.rawValue } as @Sendable (IOUSBHostObjectDestroyOptions) -> UInt)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectDestroyOptions.rawValue(IOUSBHostObjectDestroyOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7008(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectInitOptions.deviceCapture()", { IOUSBHostObjectInitOptions.deviceCapture } as @Sendable () -> IOUSBHostObjectInitOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectInitOptions.deviceCapture()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectInitOptions.rawValue(IOUSBHostObjectInitOptions)", { $0.rawValue } as @Sendable (IOUSBHostObjectInitOptions) -> UInt)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectInitOptions.rawValue(IOUSBHostObjectInitOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7011(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectInitOptions.init(rawValue:UInt)", { IOUSBHostObjectInitOptions(rawValue: $0) } as @Sendable (UInt) -> IOUSBHostObjectInitOptions)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectInitOptions.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOUSBHost.IOUSBHostObjectInitOptions.rawValue(IOUSBHostObjectInitOptions)", { $0.rawValue } as @Sendable (IOUSBHostObjectInitOptions) -> UInt)
    } else {
        try обработать("IOUSBHost.IOUSBHostObjectInitOptions.rawValue(IOUSBHostObjectInitOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
