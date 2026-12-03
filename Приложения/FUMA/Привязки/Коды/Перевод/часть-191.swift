// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import WidgetKit
@MainActor func часть16854(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WidgetKit.ActivityFamily.medium()", { ActivityFamily.medium } as @MainActor @Sendable () -> ActivityFamily)
    } else {
        try обработать("WidgetKit.ActivityFamily.medium()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WidgetKit.ActivityFamily.rawValue(ActivityFamily)", { $0.rawValue } as @MainActor @Sendable (ActivityFamily) -> Int)
    } else {
        try обработать("WidgetKit.ActivityFamily.rawValue(ActivityFamily)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16857(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WidgetKit.ActivityFamily.init(rawValue:Int)", { ActivityFamily(rawValue: $0) } as @MainActor @Sendable (Int) -> ActivityFamily?)
    } else {
        try обработать("WidgetKit.ActivityFamily.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WidgetKit.ActivityFamily.rawValue(ActivityFamily)", { $0.rawValue } as @MainActor @Sendable (ActivityFamily) -> Int)
    } else {
        try обработать("WidgetKit.ActivityFamily.rawValue(ActivityFamily)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16860(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WidgetKit.WidgetFamily.systemExtraLarge()", { WidgetFamily.systemExtraLarge } as @Sendable () -> WidgetFamily)
    } else {
        try обработать("WidgetKit.WidgetFamily.systemExtraLarge()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WidgetKit.WidgetFamily.rawValue(WidgetFamily)", { $0.rawValue } as @Sendable (WidgetFamily) -> Int)
    } else {
        try обработать("WidgetKit.WidgetFamily.rawValue(WidgetFamily)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16863(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WidgetKit.WidgetFamily.init(rawValue:Int)", { WidgetFamily(rawValue: $0) } as @Sendable (Int) -> WidgetFamily?)
    } else {
        try обработать("WidgetKit.WidgetFamily.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WidgetKit.WidgetFamily.rawValue(WidgetFamily)", { $0.rawValue } as @Sendable (WidgetFamily) -> Int)
    } else {
        try обработать("WidgetKit.WidgetFamily.rawValue(WidgetFamily)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
