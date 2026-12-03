// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CarKey
import Foundation
@MainActor func часть3828(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CarKey.ActionIdentifier.init(rawValue:Int)", { ActionIdentifier(rawValue: $0) } as @MainActor @Sendable (Int) -> ActionIdentifier)
    } else {
        try обработать("CarKey.ActionIdentifier.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CarKey.ActionIdentifier.rawValue(ActionIdentifier)", { $0.rawValue } as @MainActor @Sendable (ActionIdentifier) -> Int)
    } else {
        try обработать("CarKey.ActionIdentifier.rawValue(ActionIdentifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3831(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CarKey.ExecutionStatus.init(rawValue:Int)", { ExecutionStatus(rawValue: $0) } as @Sendable (Int) -> ExecutionStatus)
    } else {
        try обработать("CarKey.ExecutionStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CarKey.ExecutionStatus.rawValue(ExecutionStatus)", { $0.rawValue } as @Sendable (ExecutionStatus) -> Int)
    } else {
        try обработать("CarKey.ExecutionStatus.rawValue(ExecutionStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3834(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CarKey.FunctionIdentifier.init(rawValue:Int)", { FunctionIdentifier(rawValue: $0) } as @MainActor @Sendable (Int) -> FunctionIdentifier)
    } else {
        try обработать("CarKey.FunctionIdentifier.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CarKey.FunctionIdentifier.rawValue(FunctionIdentifier)", { $0.rawValue } as @MainActor @Sendable (FunctionIdentifier) -> Int)
    } else {
        try обработать("CarKey.FunctionIdentifier.rawValue(FunctionIdentifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3837(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CarKey.FunctionStatus.init(rawValue:Int)", { FunctionStatus(rawValue: $0) } as @MainActor @Sendable (Int) -> FunctionStatus)
    } else {
        try обработать("CarKey.FunctionStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CarKey.FunctionStatus.rawValue(FunctionStatus)", { $0.rawValue } as @MainActor @Sendable (FunctionStatus) -> Int)
    } else {
        try обработать("CarKey.FunctionStatus.rawValue(FunctionStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
