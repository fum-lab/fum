// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import GameplayKit
@MainActor func часть9717(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GameplayKit.GKMeshGraphTriangulationMode.centers()", { GKMeshGraphTriangulationMode.centers } as @Sendable () -> GKMeshGraphTriangulationMode)
    } else {
        try обработать("GameplayKit.GKMeshGraphTriangulationMode.centers()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GameplayKit.GKMeshGraphTriangulationMode.rawValue(GKMeshGraphTriangulationMode)", { $0.rawValue } as @Sendable (GKMeshGraphTriangulationMode) -> UInt)
    } else {
        try обработать("GameplayKit.GKMeshGraphTriangulationMode.rawValue(GKMeshGraphTriangulationMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть9720(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GameplayKit.GKMeshGraphTriangulationMode.init(rawValue:UInt)", { GKMeshGraphTriangulationMode(rawValue: $0) } as @Sendable (UInt) -> GKMeshGraphTriangulationMode)
    } else {
        try обработать("GameplayKit.GKMeshGraphTriangulationMode.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GameplayKit.GKMeshGraphTriangulationMode.rawValue(GKMeshGraphTriangulationMode)", { $0.rawValue } as @Sendable (GKMeshGraphTriangulationMode) -> UInt)
    } else {
        try обработать("GameplayKit.GKMeshGraphTriangulationMode.rawValue(GKMeshGraphTriangulationMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть9723(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GameplayKit.GKRTreeSplitStrategy.halve()", { GKRTreeSplitStrategy.halve } as @Sendable () -> GKRTreeSplitStrategy)
    } else {
        try обработать("GameplayKit.GKRTreeSplitStrategy.halve()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GameplayKit.GKRTreeSplitStrategy.rawValue(GKRTreeSplitStrategy)", { $0.rawValue } as @Sendable (GKRTreeSplitStrategy) -> Int)
    } else {
        try обработать("GameplayKit.GKRTreeSplitStrategy.rawValue(GKRTreeSplitStrategy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть9726(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GameplayKit.GKRTreeSplitStrategy.init(rawValue:Int)", { GKRTreeSplitStrategy(rawValue: $0) } as @Sendable (Int) -> GKRTreeSplitStrategy?)
    } else {
        try обработать("GameplayKit.GKRTreeSplitStrategy.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GameplayKit.GKRTreeSplitStrategy.rawValue(GKRTreeSplitStrategy)", { $0.rawValue } as @Sendable (GKRTreeSplitStrategy) -> Int)
    } else {
        try обработать("GameplayKit.GKRTreeSplitStrategy.rawValue(GKRTreeSplitStrategy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
