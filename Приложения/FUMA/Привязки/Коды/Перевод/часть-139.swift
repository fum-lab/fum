// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import OpenDirectory
@MainActor func часть14070(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "OpenDirectory.ODFrameworkErrors.init(rawValue:UInt32)", { ODFrameworkErrors(rawValue: $0) } as @Sendable (UInt32) -> ODFrameworkErrors)
    } else {
        try обработать("OpenDirectory.ODFrameworkErrors.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "OpenDirectory.ODFrameworkErrors.rawValue(ODFrameworkErrors)", { $0.rawValue } as @Sendable (ODFrameworkErrors) -> UInt32)
    } else {
        try обработать("OpenDirectory.ODFrameworkErrors.rawValue(ODFrameworkErrors)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
