// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import WorkoutKit
@MainActor func часть19416(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WorkoutKit.WorkoutScheduler.AuthorizationState.authorized()", { WorkoutScheduler.AuthorizationState.authorized } as @MainActor @Sendable () -> WorkoutScheduler.AuthorizationState)
    } else {
        try обработать("WorkoutKit.WorkoutScheduler.AuthorizationState.authorized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WorkoutKit.WorkoutScheduler.AuthorizationState.rawValue(WorkoutScheduler.AuthorizationState)", { $0.rawValue } as @MainActor @Sendable (WorkoutScheduler.AuthorizationState) -> Int)
    } else {
        try обработать("WorkoutKit.WorkoutScheduler.AuthorizationState.rawValue(WorkoutScheduler.AuthorizationState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19419(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WorkoutKit.WorkoutScheduler.AuthorizationState.init(rawValue:Int)", { WorkoutScheduler.AuthorizationState(rawValue: $0) } as @MainActor @Sendable (Int) -> WorkoutScheduler.AuthorizationState?)
    } else {
        try обработать("WorkoutKit.WorkoutScheduler.AuthorizationState.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WorkoutKit.WorkoutScheduler.AuthorizationState.rawValue(WorkoutScheduler.AuthorizationState)", { $0.rawValue } as @MainActor @Sendable (WorkoutScheduler.AuthorizationState) -> Int)
    } else {
        try обработать("WorkoutKit.WorkoutScheduler.AuthorizationState.rawValue(WorkoutScheduler.AuthorizationState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
