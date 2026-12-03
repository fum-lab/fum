// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import MusicKit
@MainActor func часть13632(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicKit.MusicTokenRequestOptions.ignoreCache()", { MusicTokenRequestOptions.ignoreCache } as @Sendable () -> MusicTokenRequestOptions)
    } else {
        try обработать("MusicKit.MusicTokenRequestOptions.ignoreCache()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicKit.MusicTokenRequestOptions.rawValue(MusicTokenRequestOptions)", { $0.rawValue } as @Sendable (MusicTokenRequestOptions) -> Int)
    } else {
        try обработать("MusicKit.MusicTokenRequestOptions.rawValue(MusicTokenRequestOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13635(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicKit.MusicTokenRequestOptions.init(rawValue:Int)", { MusicTokenRequestOptions(rawValue: $0) } as @Sendable (Int) -> MusicTokenRequestOptions)
    } else {
        try обработать("MusicKit.MusicTokenRequestOptions.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MusicKit.MusicTokenRequestOptions.rawValue(MusicTokenRequestOptions)", { $0.rawValue } as @Sendable (MusicTokenRequestOptions) -> Int)
    } else {
        try обработать("MusicKit.MusicTokenRequestOptions.rawValue(MusicTokenRequestOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
