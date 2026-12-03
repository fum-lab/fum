// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import QuickLookUI
@MainActor func часть14904(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "QuickLookUI.QLPreviewViewStyle.compact()", { QLPreviewViewStyle.compact } as @Sendable () -> QLPreviewViewStyle)
    } else {
        try обработать("QuickLookUI.QLPreviewViewStyle.compact()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "QuickLookUI.QLPreviewViewStyle.rawValue(QLPreviewViewStyle)", { $0.rawValue } as @Sendable (QLPreviewViewStyle) -> UInt)
    } else {
        try обработать("QuickLookUI.QLPreviewViewStyle.rawValue(QLPreviewViewStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть14907(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "QuickLookUI.QLPreviewViewStyle.init(rawValue:UInt)", { QLPreviewViewStyle(rawValue: $0) } as @Sendable (UInt) -> QLPreviewViewStyle?)
    } else {
        try обработать("QuickLookUI.QLPreviewViewStyle.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "QuickLookUI.QLPreviewViewStyle.rawValue(QLPreviewViewStyle)", { $0.rawValue } as @Sendable (QLPreviewViewStyle) -> UInt)
    } else {
        try обработать("QuickLookUI.QLPreviewViewStyle.rawValue(QLPreviewViewStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
