// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreMediaIO
import Foundation
@MainActor func часть6633(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMediaIO.CMIOExtensionProperty.deviceCanBeDefaultInputDevice()", { CMIOExtensionProperty.deviceCanBeDefaultInputDevice } as @Sendable () -> CMIOExtensionProperty)
    } else {
        try обработать("CoreMediaIO.CMIOExtensionProperty.deviceCanBeDefaultInputDevice()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMediaIO.CMIOExtensionProperty.rawValue(CMIOExtensionProperty)", { $0.rawValue } as @Sendable (CMIOExtensionProperty) -> String)
    } else {
        try обработать("CoreMediaIO.CMIOExtensionProperty.rawValue(CMIOExtensionProperty)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6636(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMediaIO.CMIOExtensionProperty.init(rawValue:String)", { CMIOExtensionProperty(rawValue: $0) } as @Sendable (String) -> CMIOExtensionProperty)
    } else {
        try обработать("CoreMediaIO.CMIOExtensionProperty.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreMediaIO.CMIOExtensionProperty.rawValue(CMIOExtensionProperty)", { $0.rawValue } as @Sendable (CMIOExtensionProperty) -> String)
    } else {
        try обработать("CoreMediaIO.CMIOExtensionProperty.rawValue(CMIOExtensionProperty)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6639(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6642(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6645(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6648(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6651(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6654(_ память: inout ПамятьAPI) throws {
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
