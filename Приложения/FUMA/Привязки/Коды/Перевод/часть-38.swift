// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreMediaIO
import Foundation
@MainActor func часть4425(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMediaIO.CMIOExtensionStream.ClockType.custom()", { CMIOExtensionStream.ClockType.custom } as @Sendable () -> CMIOExtensionStream.ClockType)
    } else {
        try обработать("CoreMediaIO.CMIOExtensionStream.ClockType.custom()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMediaIO.CMIOExtensionStream.ClockType.rawValue(CMIOExtensionStream.ClockType)", { $0.rawValue } as @Sendable (CMIOExtensionStream.ClockType) -> Int)
    } else {
        try обработать("CoreMediaIO.CMIOExtensionStream.ClockType.rawValue(CMIOExtensionStream.ClockType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4428(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMediaIO.CMIOExtensionStream.ClockType.init(rawValue:Int)", { CMIOExtensionStream.ClockType(rawValue: $0) } as @Sendable (Int) -> CMIOExtensionStream.ClockType?)
    } else {
        try обработать("CoreMediaIO.CMIOExtensionStream.ClockType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMediaIO.CMIOExtensionStream.ClockType.rawValue(CMIOExtensionStream.ClockType)", { $0.rawValue } as @Sendable (CMIOExtensionStream.ClockType) -> Int)
    } else {
        try обработать("CoreMediaIO.CMIOExtensionStream.ClockType.rawValue(CMIOExtensionStream.ClockType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4431(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMediaIO.CMIOExtensionStream.Direction.sink()", { CMIOExtensionStream.Direction.sink } as @Sendable () -> CMIOExtensionStream.Direction)
    } else {
        try обработать("CoreMediaIO.CMIOExtensionStream.Direction.sink()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMediaIO.CMIOExtensionStream.Direction.rawValue(CMIOExtensionStream.Direction)", { $0.rawValue } as @Sendable (CMIOExtensionStream.Direction) -> Int)
    } else {
        try обработать("CoreMediaIO.CMIOExtensionStream.Direction.rawValue(CMIOExtensionStream.Direction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4434(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMediaIO.CMIOExtensionStream.Direction.init(rawValue:Int)", { CMIOExtensionStream.Direction(rawValue: $0) } as @Sendable (Int) -> CMIOExtensionStream.Direction?)
    } else {
        try обработать("CoreMediaIO.CMIOExtensionStream.Direction.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMediaIO.CMIOExtensionStream.Direction.rawValue(CMIOExtensionStream.Direction)", { $0.rawValue } as @Sendable (CMIOExtensionStream.Direction) -> Int)
    } else {
        try обработать("CoreMediaIO.CMIOExtensionStream.Direction.rawValue(CMIOExtensionStream.Direction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4437(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMediaIO.CMIOExtensionStream.DiscontinuityFlags.sampleDropped()", { CMIOExtensionStream.DiscontinuityFlags.sampleDropped } as @Sendable () -> CMIOExtensionStream.DiscontinuityFlags)
    } else {
        try обработать("CoreMediaIO.CMIOExtensionStream.DiscontinuityFlags.sampleDropped()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMediaIO.CMIOExtensionStream.DiscontinuityFlags.rawValue(CMIOExtensionStream.DiscontinuityFlags)", { $0.rawValue } as @Sendable (CMIOExtensionStream.DiscontinuityFlags) -> UInt32)
    } else {
        try обработать("CoreMediaIO.CMIOExtensionStream.DiscontinuityFlags.rawValue(CMIOExtensionStream.DiscontinuityFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4440(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMediaIO.CMIOExtensionStream.DiscontinuityFlags.init(rawValue:UInt32)", { CMIOExtensionStream.DiscontinuityFlags(rawValue: $0) } as @Sendable (UInt32) -> CMIOExtensionStream.DiscontinuityFlags)
    } else {
        try обработать("CoreMediaIO.CMIOExtensionStream.DiscontinuityFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMediaIO.CMIOExtensionStream.DiscontinuityFlags.rawValue(CMIOExtensionStream.DiscontinuityFlags)", { $0.rawValue } as @Sendable (CMIOExtensionStream.DiscontinuityFlags) -> UInt32)
    } else {
        try обработать("CoreMediaIO.CMIOExtensionStream.DiscontinuityFlags.rawValue(CMIOExtensionStream.DiscontinuityFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
