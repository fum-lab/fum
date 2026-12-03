// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import SoundAnalysis
@MainActor func часть17946(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SoundAnalysis.SNClassifierIdentifier.version1()", { SNClassifierIdentifier.version1 } as @Sendable () -> SNClassifierIdentifier)
    } else {
        try обработать("SoundAnalysis.SNClassifierIdentifier.version1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SoundAnalysis.SNClassifierIdentifier.rawValue(SNClassifierIdentifier)", { $0.rawValue } as @Sendable (SNClassifierIdentifier) -> String)
    } else {
        try обработать("SoundAnalysis.SNClassifierIdentifier.rawValue(SNClassifierIdentifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17949(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SoundAnalysis.SNClassifierIdentifier.init(rawValue:String)", { SNClassifierIdentifier(rawValue: $0) } as @Sendable (String) -> SNClassifierIdentifier)
    } else {
        try обработать("SoundAnalysis.SNClassifierIdentifier.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SoundAnalysis.SNClassifierIdentifier.rawValue(SNClassifierIdentifier)", { $0.rawValue } as @Sendable (SNClassifierIdentifier) -> String)
    } else {
        try обработать("SoundAnalysis.SNClassifierIdentifier.rawValue(SNClassifierIdentifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17952(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть17955(_ память: inout ПамятьAPI) throws {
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
