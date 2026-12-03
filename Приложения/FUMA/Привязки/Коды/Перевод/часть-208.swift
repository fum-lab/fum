// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import xcselect
@MainActor func часть17274(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "xcselect.HostSDKPolicy.latest()", { HostSDKPolicy.latest } as @Sendable () -> HostSDKPolicy)
    } else {
        try обработать("xcselect.HostSDKPolicy.latest()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "xcselect.HostSDKPolicy.rawValue(HostSDKPolicy)", { $0.rawValue } as @Sendable (HostSDKPolicy) -> UInt32)
    } else {
        try обработать("xcselect.HostSDKPolicy.rawValue(HostSDKPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17277(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "xcselect.HostSDKPolicy.init(rawValue:UInt32)", { HostSDKPolicy(rawValue: $0) } as @Sendable (UInt32) -> HostSDKPolicy?)
    } else {
        try обработать("xcselect.HostSDKPolicy.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "xcselect.HostSDKPolicy.rawValue(HostSDKPolicy)", { $0.rawValue } as @Sendable (HostSDKPolicy) -> UInt32)
    } else {
        try обработать("xcselect.HostSDKPolicy.rawValue(HostSDKPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
