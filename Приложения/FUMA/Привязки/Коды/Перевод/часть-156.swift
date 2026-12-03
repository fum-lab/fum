// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import Runtime
@MainActor func часть15057(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Runtime.Backtrace.SymbolicationOptions.default()", { Backtrace.SymbolicationOptions.default } as @MainActor @Sendable () -> Backtrace.SymbolicationOptions)
    } else {
        try обработать("Runtime.Backtrace.SymbolicationOptions.default()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Runtime.Backtrace.SymbolicationOptions.rawValue(Backtrace.SymbolicationOptions)", { $0.rawValue } as @MainActor @Sendable (Backtrace.SymbolicationOptions) -> Int)
    } else {
        try обработать("Runtime.Backtrace.SymbolicationOptions.rawValue(Backtrace.SymbolicationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15060(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Runtime.Backtrace.SymbolicationOptions.init(rawValue:Int)", { Backtrace.SymbolicationOptions(rawValue: $0) } as @MainActor @Sendable (Int) -> Backtrace.SymbolicationOptions)
    } else {
        try обработать("Runtime.Backtrace.SymbolicationOptions.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Runtime.Backtrace.SymbolicationOptions.rawValue(Backtrace.SymbolicationOptions)", { $0.rawValue } as @MainActor @Sendable (Backtrace.SymbolicationOptions) -> Int)
    } else {
        try обработать("Runtime.Backtrace.SymbolicationOptions.rawValue(Backtrace.SymbolicationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15063(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Runtime.SectionCharacteristics.code()", { SectionCharacteristics.code } as @Sendable () -> SectionCharacteristics)
    } else {
        try обработать("Runtime.SectionCharacteristics.code()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Runtime.SectionCharacteristics.rawValue(SectionCharacteristics)", { $0.rawValue } as @Sendable (SectionCharacteristics) -> UInt32)
    } else {
        try обработать("Runtime.SectionCharacteristics.rawValue(SectionCharacteristics)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15066(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Runtime.SectionCharacteristics.init(rawValue:UInt32)", { SectionCharacteristics(rawValue: $0) } as @Sendable (UInt32) -> SectionCharacteristics)
    } else {
        try обработать("Runtime.SectionCharacteristics.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Runtime.SectionCharacteristics.rawValue(SectionCharacteristics)", { $0.rawValue } as @Sendable (SectionCharacteristics) -> UInt32)
    } else {
        try обработать("Runtime.SectionCharacteristics.rawValue(SectionCharacteristics)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
