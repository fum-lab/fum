// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Automator
import Foundation
@MainActor func часть3570(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Automator.AMError.Code.actionApplicationResourceError()", { AMError.Code.actionApplicationResourceError } as @Sendable () -> AMError.Code)
    } else {
        try обработать("Automator.AMError.Code.actionApplicationResourceError()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Automator.AMError.Code.rawValue(AMError.Code)", { $0.rawValue } as @Sendable (AMError.Code) -> Int)
    } else {
        try обработать("Automator.AMError.Code.rawValue(AMError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3573(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Automator.AMError.Code.init(rawValue:Int)", { AMError.Code(rawValue: $0) } as @Sendable (Int) -> AMError.Code?)
    } else {
        try обработать("Automator.AMError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Automator.AMError.Code.rawValue(AMError.Code)", { $0.rawValue } as @Sendable (AMError.Code) -> Int)
    } else {
        try обработать("Automator.AMError.Code.rawValue(AMError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3576(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Automator.AMLogLevel.debug()", { AMLogLevel.debug } as @Sendable () -> AMLogLevel)
    } else {
        try обработать("Automator.AMLogLevel.debug()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Automator.AMLogLevel.rawValue(AMLogLevel)", { $0.rawValue } as @Sendable (AMLogLevel) -> UInt)
    } else {
        try обработать("Automator.AMLogLevel.rawValue(AMLogLevel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3579(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Automator.AMLogLevel.init(rawValue:UInt)", { AMLogLevel(rawValue: $0) } as @Sendable (UInt) -> AMLogLevel?)
    } else {
        try обработать("Automator.AMLogLevel.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Automator.AMLogLevel.rawValue(AMLogLevel)", { $0.rawValue } as @Sendable (AMLogLevel) -> UInt)
    } else {
        try обработать("Automator.AMLogLevel.rawValue(AMLogLevel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
