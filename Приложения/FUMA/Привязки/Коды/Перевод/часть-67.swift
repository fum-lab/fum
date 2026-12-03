// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CreateMLComponents
import Foundation
@MainActor func часть7161(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CreateMLComponents.DateFeatures.day()", { DateFeatures.day } as @Sendable () -> DateFeatures)
    } else {
        try обработать("CreateMLComponents.DateFeatures.day()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CreateMLComponents.DateFeatures.rawValue(DateFeatures)", { $0.rawValue } as @Sendable (DateFeatures) -> Int)
    } else {
        try обработать("CreateMLComponents.DateFeatures.rawValue(DateFeatures)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7164(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CreateMLComponents.DateFeatures.init(rawValue:Int)", { DateFeatures(rawValue: $0) } as @Sendable (Int) -> DateFeatures)
    } else {
        try обработать("CreateMLComponents.DateFeatures.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CreateMLComponents.DateFeatures.rawValue(DateFeatures)", { $0.rawValue } as @Sendable (DateFeatures) -> Int)
    } else {
        try обработать("CreateMLComponents.DateFeatures.rawValue(DateFeatures)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7167(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CreateMLComponents.JointKey.indexDIP()", { JointKey.indexDIP } as @Sendable () -> JointKey)
    } else {
        try обработать("CreateMLComponents.JointKey.indexDIP()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CreateMLComponents.JointKey.rawValue(JointKey)", { $0.rawValue } as @Sendable (JointKey) -> String)
    } else {
        try обработать("CreateMLComponents.JointKey.rawValue(JointKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7170(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CreateMLComponents.JointKey.init(rawValue:String)", { JointKey(rawValue: $0) } as @Sendable (String) -> JointKey)
    } else {
        try обработать("CreateMLComponents.JointKey.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CreateMLComponents.JointKey.rawValue(JointKey)", { $0.rawValue } as @Sendable (JointKey) -> String)
    } else {
        try обработать("CreateMLComponents.JointKey.rawValue(JointKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7173(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CreateMLComponents.MetricsKey.source()", { MetricsKey.source } as @Sendable () -> MetricsKey)
    } else {
        try обработать("CreateMLComponents.MetricsKey.source()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CreateMLComponents.MetricsKey.rawValue(MetricsKey)", { $0.rawValue } as @Sendable (MetricsKey) -> String)
    } else {
        try обработать("CreateMLComponents.MetricsKey.rawValue(MetricsKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7176(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CreateMLComponents.MetricsKey.init(rawValue:String)", { MetricsKey(rawValue: $0) } as @Sendable (String) -> MetricsKey)
    } else {
        try обработать("CreateMLComponents.MetricsKey.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CreateMLComponents.MetricsKey.rawValue(MetricsKey)", { $0.rawValue } as @Sendable (MetricsKey) -> String)
    } else {
        try обработать("CreateMLComponents.MetricsKey.rawValue(MetricsKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
