// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreServices
import Foundation
@MainActor func часть6708(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreServices.MDLabelDomain.init(rawValue:UInt32)", { MDLabelDomain(rawValue: $0) } as @Sendable (UInt32) -> MDLabelDomain)
    } else {
        try обработать("CoreServices.MDLabelDomain.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreServices.MDLabelDomain.rawValue(MDLabelDomain)", { $0.rawValue } as @Sendable (MDLabelDomain) -> UInt32)
    } else {
        try обработать("CoreServices.MDLabelDomain.rawValue(MDLabelDomain)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6711(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreServices.MDQueryOptionFlags.init(rawValue:UInt32)", { MDQueryOptionFlags(rawValue: $0) } as @Sendable (UInt32) -> MDQueryOptionFlags)
    } else {
        try обработать("CoreServices.MDQueryOptionFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreServices.MDQueryOptionFlags.rawValue(MDQueryOptionFlags)", { $0.rawValue } as @Sendable (MDQueryOptionFlags) -> UInt32)
    } else {
        try обработать("CoreServices.MDQueryOptionFlags.rawValue(MDQueryOptionFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6714(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreServices.MDQuerySortOptionFlags.init(rawValue:UInt32)", { MDQuerySortOptionFlags(rawValue: $0) } as @Sendable (UInt32) -> MDQuerySortOptionFlags)
    } else {
        try обработать("CoreServices.MDQuerySortOptionFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreServices.MDQuerySortOptionFlags.rawValue(MDQuerySortOptionFlags)", { $0.rawValue } as @Sendable (MDQuerySortOptionFlags) -> UInt32)
    } else {
        try обработать("CoreServices.MDQuerySortOptionFlags.rawValue(MDQuerySortOptionFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6717(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreServices.SKDocumentIndexState.init(rawValue:UInt32)", { SKDocumentIndexState(rawValue: $0) } as @Sendable (UInt32) -> SKDocumentIndexState)
    } else {
        try обработать("CoreServices.SKDocumentIndexState.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreServices.SKDocumentIndexState.rawValue(SKDocumentIndexState)", { $0.rawValue } as @Sendable (SKDocumentIndexState) -> UInt32)
    } else {
        try обработать("CoreServices.SKDocumentIndexState.rawValue(SKDocumentIndexState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6720(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreServices.SKIndexType.init(rawValue:UInt32)", { SKIndexType(rawValue: $0) } as @Sendable (UInt32) -> SKIndexType)
    } else {
        try обработать("CoreServices.SKIndexType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreServices.SKIndexType.rawValue(SKIndexType)", { $0.rawValue } as @Sendable (SKIndexType) -> UInt32)
    } else {
        try обработать("CoreServices.SKIndexType.rawValue(SKIndexType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6723(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreServices.SKSearchType.init(rawValue:UInt32)", { SKSearchType(rawValue: $0) } as @Sendable (UInt32) -> SKSearchType)
    } else {
        try обработать("CoreServices.SKSearchType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreServices.SKSearchType.rawValue(SKSearchType)", { $0.rawValue } as @Sendable (SKSearchType) -> UInt32)
    } else {
        try обработать("CoreServices.SKSearchType.rawValue(SKSearchType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
