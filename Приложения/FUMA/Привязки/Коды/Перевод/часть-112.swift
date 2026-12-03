// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import JavaScriptCore
@MainActor func часть11382(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "JavaScriptCore.JSRelationCondition.equal()", { JSRelationCondition.equal } as @Sendable () -> JSRelationCondition)
    } else {
        try обработать("JavaScriptCore.JSRelationCondition.equal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "JavaScriptCore.JSRelationCondition.rawValue(JSRelationCondition)", { $0.rawValue } as @Sendable (JSRelationCondition) -> UInt32)
    } else {
        try обработать("JavaScriptCore.JSRelationCondition.rawValue(JSRelationCondition)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11385(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "JavaScriptCore.JSRelationCondition.init(rawValue:UInt32)", { JSRelationCondition(rawValue: $0) } as @Sendable (UInt32) -> JSRelationCondition?)
    } else {
        try обработать("JavaScriptCore.JSRelationCondition.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "JavaScriptCore.JSRelationCondition.rawValue(JSRelationCondition)", { $0.rawValue } as @Sendable (JSRelationCondition) -> UInt32)
    } else {
        try обработать("JavaScriptCore.JSRelationCondition.rawValue(JSRelationCondition)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11388(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "JavaScriptCore.JSType.init(rawValue:UInt32)", { JSType(rawValue: $0) } as @Sendable (UInt32) -> JSType)
    } else {
        try обработать("JavaScriptCore.JSType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "JavaScriptCore.JSType.rawValue(JSType)", { $0.rawValue } as @Sendable (JSType) -> UInt32)
    } else {
        try обработать("JavaScriptCore.JSType.rawValue(JSType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11391(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "JavaScriptCore.JSTypedArrayType.init(rawValue:UInt32)", { JSTypedArrayType(rawValue: $0) } as @Sendable (UInt32) -> JSTypedArrayType)
    } else {
        try обработать("JavaScriptCore.JSTypedArrayType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "JavaScriptCore.JSTypedArrayType.rawValue(JSTypedArrayType)", { $0.rawValue } as @Sendable (JSTypedArrayType) -> UInt32)
    } else {
        try обработать("JavaScriptCore.JSTypedArrayType.rawValue(JSTypedArrayType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
