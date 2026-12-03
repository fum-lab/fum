// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import SwiftData
@MainActor func часть18306(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SwiftData.ModelContext.NotificationKey.deletedIdentifiers()", { ModelContext.NotificationKey.deletedIdentifiers } as @MainActor @Sendable () -> ModelContext.NotificationKey)
    } else {
        try обработать("SwiftData.ModelContext.NotificationKey.deletedIdentifiers()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SwiftData.ModelContext.NotificationKey.rawValue(ModelContext.NotificationKey)", { $0.rawValue } as @MainActor @Sendable (ModelContext.NotificationKey) -> String)
    } else {
        try обработать("SwiftData.ModelContext.NotificationKey.rawValue(ModelContext.NotificationKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18309(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SwiftData.ModelContext.NotificationKey.init(rawValue:String)", { ModelContext.NotificationKey(rawValue: $0) } as @MainActor @Sendable (String) -> ModelContext.NotificationKey?)
    } else {
        try обработать("SwiftData.ModelContext.NotificationKey.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SwiftData.ModelContext.NotificationKey.rawValue(ModelContext.NotificationKey)", { $0.rawValue } as @MainActor @Sendable (ModelContext.NotificationKey) -> String)
    } else {
        try обработать("SwiftData.ModelContext.NotificationKey.rawValue(ModelContext.NotificationKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18312(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SwiftData.Schema.Relationship.DeleteRule.cascade()", { Schema.Relationship.DeleteRule.cascade } as @MainActor @Sendable () -> Schema.Relationship.DeleteRule)
    } else {
        try обработать("SwiftData.Schema.Relationship.DeleteRule.cascade()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SwiftData.Schema.Relationship.DeleteRule.rawValue(Schema.Relationship.DeleteRule)", { $0.rawValue } as @MainActor @Sendable (Schema.Relationship.DeleteRule) -> String)
    } else {
        try обработать("SwiftData.Schema.Relationship.DeleteRule.rawValue(Schema.Relationship.DeleteRule)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18315(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SwiftData.Schema.Relationship.DeleteRule.init(rawValue:String)", { Schema.Relationship.DeleteRule(rawValue: $0) } as @MainActor @Sendable (String) -> Schema.Relationship.DeleteRule?)
    } else {
        try обработать("SwiftData.Schema.Relationship.DeleteRule.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SwiftData.Schema.Relationship.DeleteRule.rawValue(Schema.Relationship.DeleteRule)", { $0.rawValue } as @MainActor @Sendable (Schema.Relationship.DeleteRule) -> String)
    } else {
        try обработать("SwiftData.Schema.Relationship.DeleteRule.rawValue(Schema.Relationship.DeleteRule)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
