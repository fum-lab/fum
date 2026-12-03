// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreFoundation
import Foundation
import MediaAccessibility
@MainActor func часть12261(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MediaAccessibility.MACaptionAppearanceBehavior.init(rawValue:CoreFoundation.CFIndex)", { MACaptionAppearanceBehavior(rawValue: $0) } as @Sendable (CoreFoundation.CFIndex) -> MACaptionAppearanceBehavior?)
    } else {
        try обработать("MediaAccessibility.MACaptionAppearanceBehavior.init(rawValue:CoreFoundation.CFIndex)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть12267(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MediaAccessibility.MACaptionAppearanceDisplayType.init(rawValue:CoreFoundation.CFIndex)", { MACaptionAppearanceDisplayType(rawValue: $0) } as @Sendable (CoreFoundation.CFIndex) -> MACaptionAppearanceDisplayType?)
    } else {
        try обработать("MediaAccessibility.MACaptionAppearanceDisplayType.init(rawValue:CoreFoundation.CFIndex)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть12273(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MediaAccessibility.MACaptionAppearanceDomain.init(rawValue:CoreFoundation.CFIndex)", { MACaptionAppearanceDomain(rawValue: $0) } as @Sendable (CoreFoundation.CFIndex) -> MACaptionAppearanceDomain?)
    } else {
        try обработать("MediaAccessibility.MACaptionAppearanceDomain.init(rawValue:CoreFoundation.CFIndex)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть12279(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MediaAccessibility.MACaptionAppearanceFontStyle.init(rawValue:CoreFoundation.CFIndex)", { MACaptionAppearanceFontStyle(rawValue: $0) } as @Sendable (CoreFoundation.CFIndex) -> MACaptionAppearanceFontStyle?)
    } else {
        try обработать("MediaAccessibility.MACaptionAppearanceFontStyle.init(rawValue:CoreFoundation.CFIndex)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть12285(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MediaAccessibility.MACaptionAppearanceTextEdgeStyle.init(rawValue:CoreFoundation.CFIndex)", { MACaptionAppearanceTextEdgeStyle(rawValue: $0) } as @Sendable (CoreFoundation.CFIndex) -> MACaptionAppearanceTextEdgeStyle?)
    } else {
        try обработать("MediaAccessibility.MACaptionAppearanceTextEdgeStyle.init(rawValue:CoreFoundation.CFIndex)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
