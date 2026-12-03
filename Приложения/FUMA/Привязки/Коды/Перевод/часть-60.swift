// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import GameSave
@MainActor func часть6429(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GameSave.GSSyncState.closed()", { GSSyncState.closed } as @Sendable () -> GSSyncState)
    } else {
        try обработать("GameSave.GSSyncState.closed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GameSave.GSSyncState.rawValue(GSSyncState)", { $0.rawValue } as @Sendable (GSSyncState) -> Int)
    } else {
        try обработать("GameSave.GSSyncState.rawValue(GSSyncState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6432(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GameSave.GSSyncState.init(rawValue:Int)", { GSSyncState(rawValue: $0) } as @Sendable (Int) -> GSSyncState?)
    } else {
        try обработать("GameSave.GSSyncState.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GameSave.GSSyncState.rawValue(GSSyncState)", { $0.rawValue } as @Sendable (GSSyncState) -> Int)
    } else {
        try обработать("GameSave.GSSyncState.rawValue(GSSyncState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
