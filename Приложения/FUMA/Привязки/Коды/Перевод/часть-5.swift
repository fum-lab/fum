// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import AVRouting
import Foundation
@MainActor func часть708(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AVRouting.AVCustomRoutingEventReason.activate()", { AVCustomRoutingEventReason.activate } as @Sendable () -> AVCustomRoutingEventReason)
    } else {
        try обработать("AVRouting.AVCustomRoutingEventReason.activate()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AVRouting.AVCustomRoutingEventReason.rawValue(AVCustomRoutingEventReason)", { $0.rawValue } as @Sendable (AVCustomRoutingEventReason) -> Int)
    } else {
        try обработать("AVRouting.AVCustomRoutingEventReason.rawValue(AVCustomRoutingEventReason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть711(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AVRouting.AVCustomRoutingEventReason.init(rawValue:Int)", { AVCustomRoutingEventReason(rawValue: $0) } as @Sendable (Int) -> AVCustomRoutingEventReason?)
    } else {
        try обработать("AVRouting.AVCustomRoutingEventReason.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AVRouting.AVCustomRoutingEventReason.rawValue(AVCustomRoutingEventReason)", { $0.rawValue } as @Sendable (AVCustomRoutingEventReason) -> Int)
    } else {
        try обработать("AVRouting.AVCustomRoutingEventReason.rawValue(AVCustomRoutingEventReason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
