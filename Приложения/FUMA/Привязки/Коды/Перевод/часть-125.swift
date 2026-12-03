// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import MediaIntelligence
@MainActor func часть13968(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MediaIntelligence.FaceGroupAnalyzer.Entity.ID.init(rawValue:String)", { FaceGroupAnalyzer.Entity.ID(rawValue: $0) } as @Sendable (String) -> FaceGroupAnalyzer.Entity.ID)
    } else {
        try обработать("MediaIntelligence.FaceGroupAnalyzer.Entity.ID.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MediaIntelligence.FaceGroupAnalyzer.Entity.ID.rawValue(FaceGroupAnalyzer.Entity.ID)", { $0.rawValue } as @Sendable (FaceGroupAnalyzer.Entity.ID) -> String)
    } else {
        try обработать("MediaIntelligence.FaceGroupAnalyzer.Entity.ID.rawValue(FaceGroupAnalyzer.Entity.ID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13971(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MediaIntelligence.FaceGroupAnalyzer.Face.ID.init(rawValue:String)", { FaceGroupAnalyzer.Face.ID(rawValue: $0) } as @Sendable (String) -> FaceGroupAnalyzer.Face.ID)
    } else {
        try обработать("MediaIntelligence.FaceGroupAnalyzer.Face.ID.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MediaIntelligence.FaceGroupAnalyzer.Face.ID.rawValue(FaceGroupAnalyzer.Face.ID)", { $0.rawValue } as @Sendable (FaceGroupAnalyzer.Face.ID) -> String)
    } else {
        try обработать("MediaIntelligence.FaceGroupAnalyzer.Face.ID.rawValue(FaceGroupAnalyzer.Face.ID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13974(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть13977(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть13980(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MediaIntelligence.MediaIntelligenceImageAsset.ID.init(rawValue:String)", { MediaIntelligenceImageAsset.ID(rawValue: $0) } as @Sendable (String) -> MediaIntelligenceImageAsset.ID)
    } else {
        try обработать("MediaIntelligence.MediaIntelligenceImageAsset.ID.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MediaIntelligence.MediaIntelligenceImageAsset.ID.rawValue(MediaIntelligenceImageAsset.ID)", { $0.rawValue } as @Sendable (MediaIntelligenceImageAsset.ID) -> String)
    } else {
        try обработать("MediaIntelligence.MediaIntelligenceImageAsset.ID.rawValue(MediaIntelligenceImageAsset.ID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13983(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MediaIntelligence.MediaIntelligenceVideoAsset.ID.init(rawValue:String)", { MediaIntelligenceVideoAsset.ID(rawValue: $0) } as @Sendable (String) -> MediaIntelligenceVideoAsset.ID)
    } else {
        try обработать("MediaIntelligence.MediaIntelligenceVideoAsset.ID.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MediaIntelligence.MediaIntelligenceVideoAsset.ID.rawValue(MediaIntelligenceVideoAsset.ID)", { $0.rawValue } as @Sendable (MediaIntelligenceVideoAsset.ID) -> String)
    } else {
        try обработать("MediaIntelligence.MediaIntelligenceVideoAsset.ID.rawValue(MediaIntelligenceVideoAsset.ID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
