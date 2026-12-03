// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import ShazamKit
@MainActor func часть17928(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ShazamKit.SHError.Code.audioDiscontinuity()", { SHError.Code.audioDiscontinuity } as @Sendable () -> SHError.Code)
    } else {
        try обработать("ShazamKit.SHError.Code.audioDiscontinuity()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ShazamKit.SHError.Code.rawValue(SHError.Code)", { $0.rawValue } as @Sendable (SHError.Code) -> Int)
    } else {
        try обработать("ShazamKit.SHError.Code.rawValue(SHError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17931(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ShazamKit.SHError.Code.init(rawValue:Int)", { SHError.Code(rawValue: $0) } as @Sendable (Int) -> SHError.Code?)
    } else {
        try обработать("ShazamKit.SHError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ShazamKit.SHError.Code.rawValue(SHError.Code)", { $0.rawValue } as @Sendable (SHError.Code) -> Int)
    } else {
        try обработать("ShazamKit.SHError.Code.rawValue(SHError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17934(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ShazamKit.SHMediaItemProperty.ISRC()", { SHMediaItemProperty.ISRC } as @Sendable () -> SHMediaItemProperty)
    } else {
        try обработать("ShazamKit.SHMediaItemProperty.ISRC()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ShazamKit.SHMediaItemProperty.rawValue(SHMediaItemProperty)", { $0.rawValue } as @Sendable (SHMediaItemProperty) -> String)
    } else {
        try обработать("ShazamKit.SHMediaItemProperty.rawValue(SHMediaItemProperty)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17937(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ShazamKit.SHMediaItemProperty.init(rawValue:String)", { SHMediaItemProperty(rawValue: $0) } as @Sendable (String) -> SHMediaItemProperty)
    } else {
        try обработать("ShazamKit.SHMediaItemProperty.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ShazamKit.SHMediaItemProperty.rawValue(SHMediaItemProperty)", { $0.rawValue } as @Sendable (SHMediaItemProperty) -> String)
    } else {
        try обработать("ShazamKit.SHMediaItemProperty.rawValue(SHMediaItemProperty)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
