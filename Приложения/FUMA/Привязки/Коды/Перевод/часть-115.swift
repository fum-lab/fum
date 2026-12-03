// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import StoreKit
@MainActor func часть12960(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.SKError.Code.clientInvalid()", { SKError.Code.clientInvalid } as @Sendable () -> SKError.Code)
    } else {
        try обработать("StoreKit.SKError.Code.clientInvalid()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.SKError.Code.rawValue(SKError.Code)", { $0.rawValue } as @Sendable (SKError.Code) -> Int)
    } else {
        try обработать("StoreKit.SKError.Code.rawValue(SKError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть12963(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.SKError.Code.init(rawValue:Int)", { SKError.Code(rawValue: $0) } as @Sendable (Int) -> SKError.Code?)
    } else {
        try обработать("StoreKit.SKError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "StoreKit.SKError.Code.rawValue(SKError.Code)", { $0.rawValue } as @Sendable (SKError.Code) -> Int)
    } else {
        try обработать("StoreKit.SKError.Code.rawValue(SKError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
