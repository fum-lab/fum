// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import PushKit
@MainActor func часть16776(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PushKit.PKPushType.fileProvider()", { PKPushType.fileProvider } as @Sendable () -> PKPushType)
    } else {
        try обработать("PushKit.PKPushType.fileProvider()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PushKit.PKPushType.rawValue(PKPushType)", { $0.rawValue } as @Sendable (PKPushType) -> String)
    } else {
        try обработать("PushKit.PKPushType.rawValue(PKPushType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16779(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PushKit.PKPushType.init(rawValue:String)", { PKPushType(rawValue: $0) } as @Sendable (String) -> PKPushType)
    } else {
        try обработать("PushKit.PKPushType.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PushKit.PKPushType.rawValue(PKPushType)", { $0.rawValue } as @Sendable (PKPushType) -> String)
    } else {
        try обработать("PushKit.PKPushType.rawValue(PKPushType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
