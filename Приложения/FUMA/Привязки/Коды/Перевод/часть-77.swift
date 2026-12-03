// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import DirectoryService
import Foundation
@MainActor func часть7506(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DirectoryService.tDirPatternMatch.init(rawValue:UInt32)", { tDirPatternMatch(rawValue: $0) } as @Sendable (UInt32) -> tDirPatternMatch)
    } else {
        try обработать("DirectoryService.tDirPatternMatch.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DirectoryService.tDirPatternMatch.rawValue(tDirPatternMatch)", { $0.rawValue } as @Sendable (tDirPatternMatch) -> UInt32)
    } else {
        try обработать("DirectoryService.tDirPatternMatch.rawValue(tDirPatternMatch)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7509(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DirectoryService.tDirStatus.init(rawValue:Int32)", { tDirStatus(rawValue: $0) } as @Sendable (Int32) -> tDirStatus)
    } else {
        try обработать("DirectoryService.tDirStatus.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DirectoryService.tDirStatus.rawValue(tDirStatus)", { $0.rawValue } as @Sendable (tDirStatus) -> Int32)
    } else {
        try обработать("DirectoryService.tDirStatus.rawValue(tDirStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
