// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import libxslt
@MainActor func часть17154(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "libxslt.xsltDebugStatusCodes.init(rawValue:UInt32)", { xsltDebugStatusCodes(rawValue: $0) } as @Sendable (UInt32) -> xsltDebugStatusCodes)
    } else {
        try обработать("libxslt.xsltDebugStatusCodes.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "libxslt.xsltDebugStatusCodes.rawValue(xsltDebugStatusCodes)", { $0.rawValue } as @Sendable (xsltDebugStatusCodes) -> UInt32)
    } else {
        try обработать("libxslt.xsltDebugStatusCodes.rawValue(xsltDebugStatusCodes)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17157(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "libxslt.xsltDebugTraceCodes.init(rawValue:Int32)", { xsltDebugTraceCodes(rawValue: $0) } as @Sendable (Int32) -> xsltDebugTraceCodes)
    } else {
        try обработать("libxslt.xsltDebugTraceCodes.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "libxslt.xsltDebugTraceCodes.rawValue(xsltDebugTraceCodes)", { $0.rawValue } as @Sendable (xsltDebugTraceCodes) -> Int32)
    } else {
        try обработать("libxslt.xsltDebugTraceCodes.rawValue(xsltDebugTraceCodes)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17160(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "libxslt.xsltLoadType.init(rawValue:UInt32)", { xsltLoadType(rawValue: $0) } as @Sendable (UInt32) -> xsltLoadType)
    } else {
        try обработать("libxslt.xsltLoadType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "libxslt.xsltLoadType.rawValue(xsltLoadType)", { $0.rawValue } as @Sendable (xsltLoadType) -> UInt32)
    } else {
        try обработать("libxslt.xsltLoadType.rawValue(xsltLoadType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17163(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "libxslt.xsltOutputType.init(rawValue:UInt32)", { xsltOutputType(rawValue: $0) } as @Sendable (UInt32) -> xsltOutputType)
    } else {
        try обработать("libxslt.xsltOutputType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "libxslt.xsltOutputType.rawValue(xsltOutputType)", { $0.rawValue } as @Sendable (xsltOutputType) -> UInt32)
    } else {
        try обработать("libxslt.xsltOutputType.rawValue(xsltOutputType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17166(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "libxslt.xsltSecurityOption.init(rawValue:UInt32)", { xsltSecurityOption(rawValue: $0) } as @Sendable (UInt32) -> xsltSecurityOption)
    } else {
        try обработать("libxslt.xsltSecurityOption.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "libxslt.xsltSecurityOption.rawValue(xsltSecurityOption)", { $0.rawValue } as @Sendable (xsltSecurityOption) -> UInt32)
    } else {
        try обработать("libxslt.xsltSecurityOption.rawValue(xsltSecurityOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17169(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "libxslt.xsltStyleType.init(rawValue:UInt32)", { xsltStyleType(rawValue: $0) } as @Sendable (UInt32) -> xsltStyleType)
    } else {
        try обработать("libxslt.xsltStyleType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "libxslt.xsltStyleType.rawValue(xsltStyleType)", { $0.rawValue } as @Sendable (xsltStyleType) -> UInt32)
    } else {
        try обработать("libxslt.xsltStyleType.rawValue(xsltStyleType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17172(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "libxslt.xsltTransformState.init(rawValue:UInt32)", { xsltTransformState(rawValue: $0) } as @Sendable (UInt32) -> xsltTransformState)
    } else {
        try обработать("libxslt.xsltTransformState.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "libxslt.xsltTransformState.rawValue(xsltTransformState)", { $0.rawValue } as @Sendable (xsltTransformState) -> UInt32)
    } else {
        try обработать("libxslt.xsltTransformState.rawValue(xsltTransformState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
