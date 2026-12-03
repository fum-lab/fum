// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import System
@MainActor func часть18600(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "System.FileFlags.archived()", { FileFlags.archived } as @Sendable () -> FileFlags)
    } else {
        try обработать("System.FileFlags.archived()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "System.FileFlags.rawValue(FileFlags)", { $0.rawValue } as @Sendable (FileFlags) -> CInterop.FileFlags)
    } else {
        try обработать("System.FileFlags.rawValue(FileFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18603(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "System.FileFlags.init(rawValue:CInterop.FileFlags)", { FileFlags(rawValue: $0) } as @Sendable (CInterop.FileFlags) -> FileFlags)
    } else {
        try обработать("System.FileFlags.init(rawValue:CInterop.FileFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "System.FileFlags.rawValue(FileFlags)", { $0.rawValue } as @Sendable (FileFlags) -> CInterop.FileFlags)
    } else {
        try обработать("System.FileFlags.rawValue(FileFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
