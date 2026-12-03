// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import ShazamKit
@MainActor func часть15714(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть15717(_ память: inout ПамятьAPI) throws {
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
