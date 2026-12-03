// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import PreferencePanes
@MainActor func часть12150(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PreferencePanes.NSPreferencePaneUnselectReply.unselectCancel()", { NSPreferencePaneUnselectReply.unselectCancel } as @Sendable () -> NSPreferencePaneUnselectReply)
    } else {
        try обработать("PreferencePanes.NSPreferencePaneUnselectReply.unselectCancel()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PreferencePanes.NSPreferencePaneUnselectReply.rawValue(NSPreferencePaneUnselectReply)", { $0.rawValue } as @Sendable (NSPreferencePaneUnselectReply) -> UInt)
    } else {
        try обработать("PreferencePanes.NSPreferencePaneUnselectReply.rawValue(NSPreferencePaneUnselectReply)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть12153(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PreferencePanes.NSPreferencePaneUnselectReply.init(rawValue:UInt)", { NSPreferencePaneUnselectReply(rawValue: $0) } as @Sendable (UInt) -> NSPreferencePaneUnselectReply?)
    } else {
        try обработать("PreferencePanes.NSPreferencePaneUnselectReply.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PreferencePanes.NSPreferencePaneUnselectReply.rawValue(NSPreferencePaneUnselectReply)", { $0.rawValue } as @Sendable (NSPreferencePaneUnselectReply) -> UInt)
    } else {
        try обработать("PreferencePanes.NSPreferencePaneUnselectReply.rawValue(NSPreferencePaneUnselectReply)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
