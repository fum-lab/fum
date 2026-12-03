// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import MapKit
import SwiftUI
@MainActor func часть11682(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MapKit.MapInteractionModes.all()", { MapInteractionModes.all } as @MainActor @Sendable () -> MapInteractionModes)
    } else {
        try обработать("MapKit.MapInteractionModes.all()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MapKit.MapInteractionModes.rawValue(MapInteractionModes)", { $0.rawValue } as @MainActor @Sendable (MapInteractionModes) -> Int)
    } else {
        try обработать("MapKit.MapInteractionModes.rawValue(MapInteractionModes)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11685(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MapKit.MapInteractionModes.init(rawValue:Int)", { MapInteractionModes(rawValue: $0) } as @MainActor @Sendable (Int) -> MapInteractionModes)
    } else {
        try обработать("MapKit.MapInteractionModes.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MapKit.MapInteractionModes.rawValue(MapInteractionModes)", { $0.rawValue } as @MainActor @Sendable (MapInteractionModes) -> Int)
    } else {
        try обработать("MapKit.MapInteractionModes.rawValue(MapInteractionModes)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
