// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import IOKit
@MainActor func часть10728(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOKit.IOURLError.init(rawValue:Int32)", { IOURLError(rawValue: $0) } as @Sendable (Int32) -> IOURLError)
    } else {
        try обработать("IOKit.IOURLError.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IOKit.IOURLError.rawValue(IOURLError)", { $0.rawValue } as @Sendable (IOURLError) -> Int32)
    } else {
        try обработать("IOKit.IOURLError.rawValue(IOURLError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
