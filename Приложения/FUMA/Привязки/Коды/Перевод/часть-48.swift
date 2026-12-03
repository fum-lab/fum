// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import DeviceCheck
import Foundation
@MainActor func часть4929(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DeviceCheck.DCError.Code.featureUnsupported()", { DCError.Code.featureUnsupported } as @Sendable () -> DCError.Code)
    } else {
        try обработать("DeviceCheck.DCError.Code.featureUnsupported()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DeviceCheck.DCError.Code.rawValue(DCError.Code)", { $0.rawValue } as @Sendable (DCError.Code) -> Int)
    } else {
        try обработать("DeviceCheck.DCError.Code.rawValue(DCError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4932(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DeviceCheck.DCError.Code.init(rawValue:Int)", { DCError.Code(rawValue: $0) } as @Sendable (Int) -> DCError.Code?)
    } else {
        try обработать("DeviceCheck.DCError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DeviceCheck.DCError.Code.rawValue(DCError.Code)", { $0.rawValue } as @Sendable (DCError.Code) -> Int)
    } else {
        try обработать("DeviceCheck.DCError.Code.rawValue(DCError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
