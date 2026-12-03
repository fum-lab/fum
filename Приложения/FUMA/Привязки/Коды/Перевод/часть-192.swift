// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import UniformTypeIdentifiers
@MainActor func часть18657(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTTagClass.filenameExtension()", { UTTagClass.filenameExtension } as @MainActor @Sendable () -> UTTagClass)
    } else {
        try обработать("UniformTypeIdentifiers.UTTagClass.filenameExtension()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTTagClass.rawValue(UTTagClass)", { $0.rawValue } as @MainActor @Sendable (UTTagClass) -> String)
    } else {
        try обработать("UniformTypeIdentifiers.UTTagClass.rawValue(UTTagClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18660(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTTagClass.init(rawValue:String)", { UTTagClass(rawValue: $0) } as @MainActor @Sendable (String) -> UTTagClass)
    } else {
        try обработать("UniformTypeIdentifiers.UTTagClass.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UniformTypeIdentifiers.UTTagClass.rawValue(UTTagClass)", { $0.rawValue } as @MainActor @Sendable (UTTagClass) -> String)
    } else {
        try обработать("UniformTypeIdentifiers.UTTagClass.rawValue(UTTagClass)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
