// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import MusicUnderstanding
@MainActor func часть15402(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicUnderstanding.KeyResult.Mode.major()", { KeyResult.Mode.major } as @Sendable () -> KeyResult.Mode)
    } else {
        try обработать("MusicUnderstanding.KeyResult.Mode.major()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicUnderstanding.KeyResult.Mode.rawValue(KeyResult.Mode)", { $0.rawValue } as @Sendable (KeyResult.Mode) -> String)
    } else {
        try обработать("MusicUnderstanding.KeyResult.Mode.rawValue(KeyResult.Mode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15405(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicUnderstanding.KeyResult.Mode.init(rawValue:String)", { KeyResult.Mode(rawValue: $0) } as @Sendable (String) -> KeyResult.Mode?)
    } else {
        try обработать("MusicUnderstanding.KeyResult.Mode.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicUnderstanding.KeyResult.Mode.rawValue(KeyResult.Mode)", { $0.rawValue } as @Sendable (KeyResult.Mode) -> String)
    } else {
        try обработать("MusicUnderstanding.KeyResult.Mode.rawValue(KeyResult.Mode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15408(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicUnderstanding.KeyResult.Tonic.a()", { KeyResult.Tonic.a } as @Sendable () -> KeyResult.Tonic)
    } else {
        try обработать("MusicUnderstanding.KeyResult.Tonic.a()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicUnderstanding.KeyResult.Tonic.rawValue(KeyResult.Tonic)", { $0.rawValue } as @Sendable (KeyResult.Tonic) -> String)
    } else {
        try обработать("MusicUnderstanding.KeyResult.Tonic.rawValue(KeyResult.Tonic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15411(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicUnderstanding.KeyResult.Tonic.init(rawValue:String)", { KeyResult.Tonic(rawValue: $0) } as @Sendable (String) -> KeyResult.Tonic?)
    } else {
        try обработать("MusicUnderstanding.KeyResult.Tonic.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicUnderstanding.KeyResult.Tonic.rawValue(KeyResult.Tonic)", { $0.rawValue } as @Sendable (KeyResult.Tonic) -> String)
    } else {
        try обработать("MusicUnderstanding.KeyResult.Tonic.rawValue(KeyResult.Tonic)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
