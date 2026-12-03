// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import JavaScriptCore
@MainActor func часть7404(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть7407(_ память: inout ПамятьAPI) throws {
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
