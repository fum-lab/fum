// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import SoundAnalysis
@MainActor func часть12840(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SoundAnalysis.SNError.Code.invalidFile()", { SNError.Code.invalidFile } as @Sendable () -> SNError.Code)
    } else {
        try обработать("SoundAnalysis.SNError.Code.invalidFile()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SoundAnalysis.SNError.Code.rawValue(SNError.Code)", { $0.rawValue } as @Sendable (SNError.Code) -> Int)
    } else {
        try обработать("SoundAnalysis.SNError.Code.rawValue(SNError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть12843(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SoundAnalysis.SNError.Code.init(rawValue:Int)", { SNError.Code(rawValue: $0) } as @Sendable (Int) -> SNError.Code?)
    } else {
        try обработать("SoundAnalysis.SNError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SoundAnalysis.SNError.Code.rawValue(SNError.Code)", { $0.rawValue } as @Sendable (SNError.Code) -> Int)
    } else {
        try обработать("SoundAnalysis.SNError.Code.rawValue(SNError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
