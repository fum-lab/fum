// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import FinderSync
import Foundation
@MainActor func часть8172(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FinderSync.FIMenuKind.contextualMenuForContainer()", { FIMenuKind.contextualMenuForContainer } as @Sendable () -> FIMenuKind)
    } else {
        try обработать("FinderSync.FIMenuKind.contextualMenuForContainer()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FinderSync.FIMenuKind.rawValue(FIMenuKind)", { $0.rawValue } as @Sendable (FIMenuKind) -> UInt)
    } else {
        try обработать("FinderSync.FIMenuKind.rawValue(FIMenuKind)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8175(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FinderSync.FIMenuKind.init(rawValue:UInt)", { FIMenuKind(rawValue: $0) } as @Sendable (UInt) -> FIMenuKind?)
    } else {
        try обработать("FinderSync.FIMenuKind.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FinderSync.FIMenuKind.rawValue(FIMenuKind)", { $0.rawValue } as @Sendable (FIMenuKind) -> UInt)
    } else {
        try обработать("FinderSync.FIMenuKind.rawValue(FIMenuKind)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
