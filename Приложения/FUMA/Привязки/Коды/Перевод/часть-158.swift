// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import QuickLook
@MainActor func часть16980(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "QuickLook.QLPreviewPDFStyle.init(rawValue:UInt32)", { QLPreviewPDFStyle(rawValue: $0) } as @Sendable (UInt32) -> QLPreviewPDFStyle)
    } else {
        try обработать("QuickLook.QLPreviewPDFStyle.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "QuickLook.QLPreviewPDFStyle.rawValue(QLPreviewPDFStyle)", { $0.rawValue } as @Sendable (QLPreviewPDFStyle) -> UInt32)
    } else {
        try обработать("QuickLook.QLPreviewPDFStyle.rawValue(QLPreviewPDFStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
