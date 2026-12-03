// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import ColorSync
import Foundation
@MainActor func часть4059(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ColorSync.ColorSyncAlphaInfo.init(rawValue:UInt32)", { ColorSyncAlphaInfo(rawValue: $0) } as @Sendable (UInt32) -> ColorSyncAlphaInfo)
    } else {
        try обработать("ColorSync.ColorSyncAlphaInfo.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ColorSync.ColorSyncAlphaInfo.rawValue(ColorSyncAlphaInfo)", { $0.rawValue } as @Sendable (ColorSyncAlphaInfo) -> UInt32)
    } else {
        try обработать("ColorSync.ColorSyncAlphaInfo.rawValue(ColorSyncAlphaInfo)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4062(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ColorSync.ColorSyncDataDepth.init(rawValue:UInt32)", { ColorSyncDataDepth(rawValue: $0) } as @Sendable (UInt32) -> ColorSyncDataDepth)
    } else {
        try обработать("ColorSync.ColorSyncDataDepth.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ColorSync.ColorSyncDataDepth.rawValue(ColorSyncDataDepth)", { $0.rawValue } as @Sendable (ColorSyncDataDepth) -> UInt32)
    } else {
        try обработать("ColorSync.ColorSyncDataDepth.rawValue(ColorSyncDataDepth)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
