// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import AdServices
import Foundation
@MainActor func часть1005(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AdServices.AAAttributionError.Code.internalError()", { AAAttributionError.Code.internalError } as @Sendable () -> AAAttributionError.Code)
    } else {
        try обработать("AdServices.AAAttributionError.Code.internalError()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AdServices.AAAttributionError.Code.rawValue(AAAttributionError.Code)", { $0.rawValue } as @Sendable (AAAttributionError.Code) -> Int)
    } else {
        try обработать("AdServices.AAAttributionError.Code.rawValue(AAAttributionError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1008(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AdServices.AAAttributionError.Code.init(rawValue:Int)", { AAAttributionError.Code(rawValue: $0) } as @Sendable (Int) -> AAAttributionError.Code?)
    } else {
        try обработать("AdServices.AAAttributionError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AdServices.AAAttributionError.Code.rawValue(AAAttributionError.Code)", { $0.rawValue } as @Sendable (AAAttributionError.Code) -> Int)
    } else {
        try обработать("AdServices.AAAttributionError.Code.rawValue(AAAttributionError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
