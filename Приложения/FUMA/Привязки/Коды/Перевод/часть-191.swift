// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import Tcl
@MainActor func часть18648(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Tcl.Tcl_PathType.init(rawValue:UInt32)", { Tcl_PathType(rawValue: $0) } as @Sendable (UInt32) -> Tcl_PathType)
    } else {
        try обработать("Tcl.Tcl_PathType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Tcl.Tcl_PathType.rawValue(Tcl_PathType)", { $0.rawValue } as @Sendable (Tcl_PathType) -> UInt32)
    } else {
        try обработать("Tcl.Tcl_PathType.rawValue(Tcl_PathType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18651(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Tcl.Tcl_QueuePosition.init(rawValue:UInt32)", { Tcl_QueuePosition(rawValue: $0) } as @Sendable (UInt32) -> Tcl_QueuePosition)
    } else {
        try обработать("Tcl.Tcl_QueuePosition.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Tcl.Tcl_QueuePosition.rawValue(Tcl_QueuePosition)", { $0.rawValue } as @Sendable (Tcl_QueuePosition) -> UInt32)
    } else {
        try обработать("Tcl.Tcl_QueuePosition.rawValue(Tcl_QueuePosition)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18654(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Tcl.Tcl_ValueType.init(rawValue:UInt32)", { Tcl_ValueType(rawValue: $0) } as @Sendable (UInt32) -> Tcl_ValueType)
    } else {
        try обработать("Tcl.Tcl_ValueType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Tcl.Tcl_ValueType.rawValue(Tcl_ValueType)", { $0.rawValue } as @Sendable (Tcl_ValueType) -> UInt32)
    } else {
        try обработать("Tcl.Tcl_ValueType.rawValue(Tcl_ValueType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
