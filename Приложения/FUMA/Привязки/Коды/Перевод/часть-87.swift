// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import FileProviderUI
import Foundation
@MainActor func часть7017(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FileProviderUI.FPUIExtensionErrorCode.failed()", { FPUIExtensionErrorCode.failed } as @Sendable () -> FPUIExtensionErrorCode)
    } else {
        try обработать("FileProviderUI.FPUIExtensionErrorCode.failed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FileProviderUI.FPUIExtensionErrorCode.rawValue(FPUIExtensionErrorCode)", { $0.rawValue } as @Sendable (FPUIExtensionErrorCode) -> UInt)
    } else {
        try обработать("FileProviderUI.FPUIExtensionErrorCode.rawValue(FPUIExtensionErrorCode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7020(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FileProviderUI.FPUIExtensionErrorCode.init(rawValue:UInt)", { FPUIExtensionErrorCode(rawValue: $0) } as @Sendable (UInt) -> FPUIExtensionErrorCode?)
    } else {
        try обработать("FileProviderUI.FPUIExtensionErrorCode.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FileProviderUI.FPUIExtensionErrorCode.rawValue(FPUIExtensionErrorCode)", { $0.rawValue } as @Sendable (FPUIExtensionErrorCode) -> UInt)
    } else {
        try обработать("FileProviderUI.FPUIExtensionErrorCode.rawValue(FPUIExtensionErrorCode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
