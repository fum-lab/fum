// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import ExecutionPolicy
import Foundation
@MainActor func часть5091(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ExecutionPolicy.EPDeveloperToolStatus.authorized()", { EPDeveloperToolStatus.authorized } as @Sendable () -> EPDeveloperToolStatus)
    } else {
        try обработать("ExecutionPolicy.EPDeveloperToolStatus.authorized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ExecutionPolicy.EPDeveloperToolStatus.rawValue(EPDeveloperToolStatus)", { $0.rawValue } as @Sendable (EPDeveloperToolStatus) -> Int)
    } else {
        try обработать("ExecutionPolicy.EPDeveloperToolStatus.rawValue(EPDeveloperToolStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5094(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ExecutionPolicy.EPDeveloperToolStatus.init(rawValue:Int)", { EPDeveloperToolStatus(rawValue: $0) } as @Sendable (Int) -> EPDeveloperToolStatus?)
    } else {
        try обработать("ExecutionPolicy.EPDeveloperToolStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ExecutionPolicy.EPDeveloperToolStatus.rawValue(EPDeveloperToolStatus)", { $0.rawValue } as @Sendable (EPDeveloperToolStatus) -> Int)
    } else {
        try обработать("ExecutionPolicy.EPDeveloperToolStatus.rawValue(EPDeveloperToolStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5097(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ExecutionPolicy.EPError.Code.generic()", { EPError.Code.generic } as @Sendable () -> EPError.Code)
    } else {
        try обработать("ExecutionPolicy.EPError.Code.generic()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ExecutionPolicy.EPError.Code.rawValue(EPError.Code)", { $0.rawValue } as @Sendable (EPError.Code) -> Int)
    } else {
        try обработать("ExecutionPolicy.EPError.Code.rawValue(EPError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5100(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ExecutionPolicy.EPError.Code.init(rawValue:Int)", { EPError.Code(rawValue: $0) } as @Sendable (Int) -> EPError.Code?)
    } else {
        try обработать("ExecutionPolicy.EPError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ExecutionPolicy.EPError.Code.rawValue(EPError.Code)", { $0.rawValue } as @Sendable (EPError.Code) -> Int)
    } else {
        try обработать("ExecutionPolicy.EPError.Code.rawValue(EPError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
