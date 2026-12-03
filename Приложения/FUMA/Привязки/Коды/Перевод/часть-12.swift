// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import AppIntents
import Foundation
@MainActor func часть1020(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.ConfirmationConditions.lowConfidenceSource()", { ConfirmationConditions.lowConfidenceSource } as @Sendable () -> ConfirmationConditions)
    } else {
        try обработать("AppIntents.ConfirmationConditions.lowConfidenceSource()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.ConfirmationConditions.rawValue(ConfirmationConditions)", { $0.rawValue } as @Sendable (ConfirmationConditions) -> Int)
    } else {
        try обработать("AppIntents.ConfirmationConditions.rawValue(ConfirmationConditions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1023(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.ConfirmationConditions.init(rawValue:Int)", { ConfirmationConditions(rawValue: $0) } as @Sendable (Int) -> ConfirmationConditions)
    } else {
        try обработать("AppIntents.ConfirmationConditions.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.ConfirmationConditions.rawValue(ConfirmationConditions)", { $0.rawValue } as @Sendable (ConfirmationConditions) -> Int)
    } else {
        try обработать("AppIntents.ConfirmationConditions.rawValue(ConfirmationConditions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1026(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.EntityOwnership.public()", { EntityOwnership.public } as @Sendable () -> EntityOwnership)
    } else {
        try обработать("AppIntents.EntityOwnership.public()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.EntityOwnership.rawValue(EntityOwnership)", { $0.rawValue } as @Sendable (EntityOwnership) -> Int)
    } else {
        try обработать("AppIntents.EntityOwnership.rawValue(EntityOwnership)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1029(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.EntityOwnership.init(rawValue:Int)", { EntityOwnership(rawValue: $0) } as @Sendable (Int) -> EntityOwnership)
    } else {
        try обработать("AppIntents.EntityOwnership.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.EntityOwnership.rawValue(EntityOwnership)", { $0.rawValue } as @Sendable (EntityOwnership) -> Int)
    } else {
        try обработать("AppIntents.EntityOwnership.rawValue(EntityOwnership)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1032(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.EntityPropertyModifiers.readOnly()", { EntityPropertyModifiers.readOnly } as @MainActor @Sendable () -> EntityPropertyModifiers)
    } else {
        try обработать("AppIntents.EntityPropertyModifiers.readOnly()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.EntityPropertyModifiers.rawValue(EntityPropertyModifiers)", { $0.rawValue } as @MainActor @Sendable (EntityPropertyModifiers) -> Int)
    } else {
        try обработать("AppIntents.EntityPropertyModifiers.rawValue(EntityPropertyModifiers)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1035(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.EntityPropertyModifiers.init(rawValue:Int)", { EntityPropertyModifiers(rawValue: $0) } as @MainActor @Sendable (Int) -> EntityPropertyModifiers)
    } else {
        try обработать("AppIntents.EntityPropertyModifiers.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.EntityPropertyModifiers.rawValue(EntityPropertyModifiers)", { $0.rawValue } as @MainActor @Sendable (EntityPropertyModifiers) -> Int)
    } else {
        try обработать("AppIntents.EntityPropertyModifiers.rawValue(EntityPropertyModifiers)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1038(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.IntentExecutionTargets.appIntentsExtension()", { IntentExecutionTargets.appIntentsExtension } as @Sendable () -> IntentExecutionTargets)
    } else {
        try обработать("AppIntents.IntentExecutionTargets.appIntentsExtension()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.IntentExecutionTargets.rawValue(IntentExecutionTargets)", { $0.rawValue } as @Sendable (IntentExecutionTargets) -> Int)
    } else {
        try обработать("AppIntents.IntentExecutionTargets.rawValue(IntentExecutionTargets)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1041(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.IntentExecutionTargets.init(rawValue:Int)", { IntentExecutionTargets(rawValue: $0) } as @Sendable (Int) -> IntentExecutionTargets)
    } else {
        try обработать("AppIntents.IntentExecutionTargets.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.IntentExecutionTargets.rawValue(IntentExecutionTargets)", { $0.rawValue } as @Sendable (IntentExecutionTargets) -> Int)
    } else {
        try обработать("AppIntents.IntentExecutionTargets.rawValue(IntentExecutionTargets)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1044(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.IntentModes.background()", { IntentModes.background } as @Sendable () -> IntentModes)
    } else {
        try обработать("AppIntents.IntentModes.background()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.IntentModes.rawValue(IntentModes)", { $0.rawValue } as @Sendable (IntentModes) -> Int)
    } else {
        try обработать("AppIntents.IntentModes.rawValue(IntentModes)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1047(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.IntentModes.init(rawValue:Int)", { IntentModes(rawValue: $0) } as @Sendable (Int) -> IntentModes)
    } else {
        try обработать("AppIntents.IntentModes.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.IntentModes.rawValue(IntentModes)", { $0.rawValue } as @Sendable (IntentModes) -> Int)
    } else {
        try обработать("AppIntents.IntentModes.rawValue(IntentModes)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1050(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.LongRunningTaskOptions.requiresGPU()", { LongRunningTaskOptions.requiresGPU } as @Sendable () -> LongRunningTaskOptions)
    } else {
        try обработать("AppIntents.LongRunningTaskOptions.requiresGPU()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.LongRunningTaskOptions.rawValue(LongRunningTaskOptions)", { $0.rawValue } as @Sendable (LongRunningTaskOptions) -> Int)
    } else {
        try обработать("AppIntents.LongRunningTaskOptions.rawValue(LongRunningTaskOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1053(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.LongRunningTaskOptions.init(rawValue:Int)", { LongRunningTaskOptions(rawValue: $0) } as @Sendable (Int) -> LongRunningTaskOptions)
    } else {
        try обработать("AppIntents.LongRunningTaskOptions.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.LongRunningTaskOptions.rawValue(LongRunningTaskOptions)", { $0.rawValue } as @Sendable (LongRunningTaskOptions) -> Int)
    } else {
        try обработать("AppIntents.LongRunningTaskOptions.rawValue(LongRunningTaskOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
