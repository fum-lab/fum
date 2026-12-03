// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import IntentsUI
@MainActor func часть11376(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IntentsUI.INUIAddVoiceShortcutButtonStyle.automatic()", { INUIAddVoiceShortcutButtonStyle.automatic } as @Sendable () -> INUIAddVoiceShortcutButtonStyle)
    } else {
        try обработать("IntentsUI.INUIAddVoiceShortcutButtonStyle.automatic()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IntentsUI.INUIAddVoiceShortcutButtonStyle.rawValue(INUIAddVoiceShortcutButtonStyle)", { $0.rawValue } as @Sendable (INUIAddVoiceShortcutButtonStyle) -> UInt)
    } else {
        try обработать("IntentsUI.INUIAddVoiceShortcutButtonStyle.rawValue(INUIAddVoiceShortcutButtonStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11379(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IntentsUI.INUIAddVoiceShortcutButtonStyle.init(rawValue:UInt)", { INUIAddVoiceShortcutButtonStyle(rawValue: $0) } as @Sendable (UInt) -> INUIAddVoiceShortcutButtonStyle?)
    } else {
        try обработать("IntentsUI.INUIAddVoiceShortcutButtonStyle.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IntentsUI.INUIAddVoiceShortcutButtonStyle.rawValue(INUIAddVoiceShortcutButtonStyle)", { $0.rawValue } as @Sendable (INUIAddVoiceShortcutButtonStyle) -> UInt)
    } else {
        try обработать("IntentsUI.INUIAddVoiceShortcutButtonStyle.rawValue(INUIAddVoiceShortcutButtonStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
