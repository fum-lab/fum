// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import PencilKit
@MainActor func часть11886(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PencilKit.PKContentVersion.latest()", { PKContentVersion.latest } as @Sendable () -> PKContentVersion)
    } else {
        try обработать("PencilKit.PKContentVersion.latest()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PencilKit.PKContentVersion.rawValue(PKContentVersion)", { $0.rawValue } as @Sendable (PKContentVersion) -> Int)
    } else {
        try обработать("PencilKit.PKContentVersion.rawValue(PKContentVersion)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11889(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PencilKit.PKContentVersion.init(rawValue:Int)", { PKContentVersion(rawValue: $0) } as @Sendable (Int) -> PKContentVersion?)
    } else {
        try обработать("PencilKit.PKContentVersion.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PencilKit.PKContentVersion.rawValue(PKContentVersion)", { $0.rawValue } as @Sendable (PKContentVersion) -> Int)
    } else {
        try обработать("PencilKit.PKContentVersion.rawValue(PKContentVersion)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
