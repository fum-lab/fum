// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import FileProviderUI
import Foundation
@MainActor func часть8163(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FileProviderUI.FPUIActionIdentifier.init(rawValue:String)", { FPUIActionIdentifier(rawValue: $0) } as @Sendable (String) -> FPUIActionIdentifier)
    } else {
        try обработать("FileProviderUI.FPUIActionIdentifier.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FileProviderUI.FPUIActionIdentifier.rawValue(FPUIActionIdentifier)", { $0.rawValue } as @Sendable (FPUIActionIdentifier) -> String)
    } else {
        try обработать("FileProviderUI.FPUIActionIdentifier.rawValue(FPUIActionIdentifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8166(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть8169(_ память: inout ПамятьAPI) throws {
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
