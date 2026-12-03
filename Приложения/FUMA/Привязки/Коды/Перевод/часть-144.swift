// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import ParavirtualizedGraphics
@MainActor func часть14364(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ParavirtualizedGraphics.PGResumeErrorCode.incompatibleDevice()", { PGResumeErrorCode.incompatibleDevice } as @Sendable () -> PGResumeErrorCode)
    } else {
        try обработать("ParavirtualizedGraphics.PGResumeErrorCode.incompatibleDevice()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ParavirtualizedGraphics.PGResumeErrorCode.rawValue(PGResumeErrorCode)", { $0.rawValue } as @Sendable (PGResumeErrorCode) -> UInt)
    } else {
        try обработать("ParavirtualizedGraphics.PGResumeErrorCode.rawValue(PGResumeErrorCode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть14367(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ParavirtualizedGraphics.PGResumeErrorCode.init(rawValue:UInt)", { PGResumeErrorCode(rawValue: $0) } as @Sendable (UInt) -> PGResumeErrorCode?)
    } else {
        try обработать("ParavirtualizedGraphics.PGResumeErrorCode.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ParavirtualizedGraphics.PGResumeErrorCode.rawValue(PGResumeErrorCode)", { $0.rawValue } as @Sendable (PGResumeErrorCode) -> UInt)
    } else {
        try обработать("ParavirtualizedGraphics.PGResumeErrorCode.rawValue(PGResumeErrorCode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
