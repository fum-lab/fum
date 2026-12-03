// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import MediaIntelligence
@MainActor func часть12312(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MediaIntelligence.FaceGroupAnalyzer.State.ready()", { FaceGroupAnalyzer.State.ready } as @Sendable () -> FaceGroupAnalyzer.State)
    } else {
        try обработать("MediaIntelligence.FaceGroupAnalyzer.State.ready()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MediaIntelligence.FaceGroupAnalyzer.State.rawValue(FaceGroupAnalyzer.State)", { $0.rawValue } as @Sendable (FaceGroupAnalyzer.State) -> Int)
    } else {
        try обработать("MediaIntelligence.FaceGroupAnalyzer.State.rawValue(FaceGroupAnalyzer.State)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть12315(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MediaIntelligence.FaceGroupAnalyzer.State.init(rawValue:Int)", { FaceGroupAnalyzer.State(rawValue: $0) } as @Sendable (Int) -> FaceGroupAnalyzer.State?)
    } else {
        try обработать("MediaIntelligence.FaceGroupAnalyzer.State.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MediaIntelligence.FaceGroupAnalyzer.State.rawValue(FaceGroupAnalyzer.State)", { $0.rawValue } as @Sendable (FaceGroupAnalyzer.State) -> Int)
    } else {
        try обработать("MediaIntelligence.FaceGroupAnalyzer.State.rawValue(FaceGroupAnalyzer.State)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
