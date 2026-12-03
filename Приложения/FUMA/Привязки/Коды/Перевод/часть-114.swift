// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import LinkPresentation
@MainActor func часть11424(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LinkPresentation.LPError.Code.metadataFetchCancelled()", { LPError.Code.metadataFetchCancelled } as @Sendable () -> LPError.Code)
    } else {
        try обработать("LinkPresentation.LPError.Code.metadataFetchCancelled()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LinkPresentation.LPError.Code.rawValue(LPError.Code)", { $0.rawValue } as @Sendable (LPError.Code) -> Int)
    } else {
        try обработать("LinkPresentation.LPError.Code.rawValue(LPError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11427(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LinkPresentation.LPError.Code.init(rawValue:Int)", { LPError.Code(rawValue: $0) } as @Sendable (Int) -> LPError.Code?)
    } else {
        try обработать("LinkPresentation.LPError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "LinkPresentation.LPError.Code.rawValue(LPError.Code)", { $0.rawValue } as @Sendable (LPError.Code) -> Int)
    } else {
        try обработать("LinkPresentation.LPError.Code.rawValue(LPError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
