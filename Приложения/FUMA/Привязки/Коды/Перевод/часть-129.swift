// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import MetricKit
@MainActor func часть13524(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MetricKit.MetricManager.LaunchTaskError.Reason.duplicateTask()", { MetricManager.LaunchTaskError.Reason.duplicateTask } as @Sendable () -> MetricManager.LaunchTaskError.Reason)
    } else {
        try обработать("MetricKit.MetricManager.LaunchTaskError.Reason.duplicateTask()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MetricKit.MetricManager.LaunchTaskError.Reason.rawValue(MetricManager.LaunchTaskError.Reason)", { $0.rawValue } as @Sendable (MetricManager.LaunchTaskError.Reason) -> Int)
    } else {
        try обработать("MetricKit.MetricManager.LaunchTaskError.Reason.rawValue(MetricManager.LaunchTaskError.Reason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13527(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MetricKit.MetricManager.LaunchTaskError.Reason.init(rawValue:Int)", { MetricManager.LaunchTaskError.Reason(rawValue: $0) } as @Sendable (Int) -> MetricManager.LaunchTaskError.Reason?)
    } else {
        try обработать("MetricKit.MetricManager.LaunchTaskError.Reason.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "MetricKit.MetricManager.LaunchTaskError.Reason.rawValue(MetricManager.LaunchTaskError.Reason)", { $0.rawValue } as @Sendable (MetricManager.LaunchTaskError.Reason) -> Int)
    } else {
        try обработать("MetricKit.MetricManager.LaunchTaskError.Reason.rawValue(MetricManager.LaunchTaskError.Reason)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
