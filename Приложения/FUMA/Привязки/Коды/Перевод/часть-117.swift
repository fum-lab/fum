// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import SystemExtensions
@MainActor func часть12990(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemExtensions.OSSystemExtensionError.Code.authorizationRequired()", { OSSystemExtensionError.Code.authorizationRequired } as @Sendable () -> OSSystemExtensionError.Code)
    } else {
        try обработать("SystemExtensions.OSSystemExtensionError.Code.authorizationRequired()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemExtensions.OSSystemExtensionError.Code.rawValue(OSSystemExtensionError.Code)", { $0.rawValue } as @Sendable (OSSystemExtensionError.Code) -> Int)
    } else {
        try обработать("SystemExtensions.OSSystemExtensionError.Code.rawValue(OSSystemExtensionError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть12993(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemExtensions.OSSystemExtensionError.Code.init(rawValue:Int)", { OSSystemExtensionError.Code(rawValue: $0) } as @Sendable (Int) -> OSSystemExtensionError.Code?)
    } else {
        try обработать("SystemExtensions.OSSystemExtensionError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemExtensions.OSSystemExtensionError.Code.rawValue(OSSystemExtensionError.Code)", { $0.rawValue } as @Sendable (OSSystemExtensionError.Code) -> Int)
    } else {
        try обработать("SystemExtensions.OSSystemExtensionError.Code.rawValue(OSSystemExtensionError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть12996(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemExtensions.OSSystemExtensionRequest.ReplacementAction.cancel()", { OSSystemExtensionRequest.ReplacementAction.cancel } as @Sendable () -> OSSystemExtensionRequest.ReplacementAction)
    } else {
        try обработать("SystemExtensions.OSSystemExtensionRequest.ReplacementAction.cancel()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemExtensions.OSSystemExtensionRequest.ReplacementAction.rawValue(OSSystemExtensionRequest.ReplacementAction)", { $0.rawValue } as @Sendable (OSSystemExtensionRequest.ReplacementAction) -> Int)
    } else {
        try обработать("SystemExtensions.OSSystemExtensionRequest.ReplacementAction.rawValue(OSSystemExtensionRequest.ReplacementAction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть12999(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemExtensions.OSSystemExtensionRequest.ReplacementAction.init(rawValue:Int)", { OSSystemExtensionRequest.ReplacementAction(rawValue: $0) } as @Sendable (Int) -> OSSystemExtensionRequest.ReplacementAction?)
    } else {
        try обработать("SystemExtensions.OSSystemExtensionRequest.ReplacementAction.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemExtensions.OSSystemExtensionRequest.ReplacementAction.rawValue(OSSystemExtensionRequest.ReplacementAction)", { $0.rawValue } as @Sendable (OSSystemExtensionRequest.ReplacementAction) -> Int)
    } else {
        try обработать("SystemExtensions.OSSystemExtensionRequest.ReplacementAction.rawValue(OSSystemExtensionRequest.ReplacementAction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13002(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemExtensions.OSSystemExtensionRequest.Result.completed()", { OSSystemExtensionRequest.Result.completed } as @Sendable () -> OSSystemExtensionRequest.Result)
    } else {
        try обработать("SystemExtensions.OSSystemExtensionRequest.Result.completed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemExtensions.OSSystemExtensionRequest.Result.rawValue(OSSystemExtensionRequest.Result)", { $0.rawValue } as @Sendable (OSSystemExtensionRequest.Result) -> Int)
    } else {
        try обработать("SystemExtensions.OSSystemExtensionRequest.Result.rawValue(OSSystemExtensionRequest.Result)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13005(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemExtensions.OSSystemExtensionRequest.Result.init(rawValue:Int)", { OSSystemExtensionRequest.Result(rawValue: $0) } as @Sendable (Int) -> OSSystemExtensionRequest.Result?)
    } else {
        try обработать("SystemExtensions.OSSystemExtensionRequest.Result.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SystemExtensions.OSSystemExtensionRequest.Result.rawValue(OSSystemExtensionRequest.Result)", { $0.rawValue } as @Sendable (OSSystemExtensionRequest.Result) -> Int)
    } else {
        try обработать("SystemExtensions.OSSystemExtensionRequest.Result.rawValue(OSSystemExtensionRequest.Result)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
