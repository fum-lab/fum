// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CreateMLComponents
import Foundation
@MainActor func часть6054(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CreateMLComponents.DateFeatures.day()", { DateFeatures.day } as @Sendable () -> DateFeatures)
    } else {
        try обработать("CreateMLComponents.DateFeatures.day()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CreateMLComponents.DateFeatures.rawValue(DateFeatures)", { $0.rawValue } as @Sendable (DateFeatures) -> Int)
    } else {
        try обработать("CreateMLComponents.DateFeatures.rawValue(DateFeatures)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6057(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CreateMLComponents.DateFeatures.init(rawValue:Int)", { DateFeatures(rawValue: $0) } as @Sendable (Int) -> DateFeatures)
    } else {
        try обработать("CreateMLComponents.DateFeatures.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CreateMLComponents.DateFeatures.rawValue(DateFeatures)", { $0.rawValue } as @Sendable (DateFeatures) -> Int)
    } else {
        try обработать("CreateMLComponents.DateFeatures.rawValue(DateFeatures)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
