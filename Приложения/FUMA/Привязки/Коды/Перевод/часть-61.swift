// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreSpotlight
import Foundation
import FoundationModels
@MainActor func часть6762(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreSpotlight.SearchPipelineDataType.count()", { SearchPipelineDataType.count } as @Sendable () -> SearchPipelineDataType)
    } else {
        try обработать("CoreSpotlight.SearchPipelineDataType.count()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreSpotlight.SearchPipelineDataType.rawValue(SearchPipelineDataType)", { $0.rawValue } as @Sendable (SearchPipelineDataType) -> String)
    } else {
        try обработать("CoreSpotlight.SearchPipelineDataType.rawValue(SearchPipelineDataType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6765(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreSpotlight.SearchPipelineDataType.init(rawValue:String)", { SearchPipelineDataType(rawValue: $0) } as @Sendable (String) -> SearchPipelineDataType?)
    } else {
        try обработать("CoreSpotlight.SearchPipelineDataType.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreSpotlight.SearchPipelineDataType.rawValue(SearchPipelineDataType)", { $0.rawValue } as @Sendable (SearchPipelineDataType) -> String)
    } else {
        try обработать("CoreSpotlight.SearchPipelineDataType.rawValue(SearchPipelineDataType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
