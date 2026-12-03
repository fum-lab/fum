// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import DataDetection
import Foundation
@MainActor func часть7440(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DataDetection.DataDetector.MatchType.all()", { DataDetector.MatchType.all } as @Sendable () -> DataDetector.MatchType)
    } else {
        try обработать("DataDetection.DataDetector.MatchType.all()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DataDetection.DataDetector.MatchType.rawValue(DataDetector.MatchType)", { $0.rawValue } as @Sendable (DataDetector.MatchType) -> UInt64)
    } else {
        try обработать("DataDetection.DataDetector.MatchType.rawValue(DataDetector.MatchType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7443(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DataDetection.DataDetector.MatchType.init(rawValue:UInt64)", { DataDetector.MatchType(rawValue: $0) } as @Sendable (UInt64) -> DataDetector.MatchType)
    } else {
        try обработать("DataDetection.DataDetector.MatchType.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DataDetection.DataDetector.MatchType.rawValue(DataDetector.MatchType)", { $0.rawValue } as @Sendable (DataDetector.MatchType) -> UInt64)
    } else {
        try обработать("DataDetection.DataDetector.MatchType.rawValue(DataDetector.MatchType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
