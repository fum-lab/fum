// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import AppIntents
import Foundation
@MainActor func часть1314(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть1317(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть1320(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть1323(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть1326(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть1329(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть1332(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть1335(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть1338(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть1341(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть1344(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.IntentPerson.ParameterMode.contact()", { IntentPerson.ParameterMode.contact } as @MainActor @Sendable () -> IntentPerson.ParameterMode)
    } else {
        try обработать("AppIntents.IntentPerson.ParameterMode.contact()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.IntentPerson.ParameterMode.rawValue(IntentPerson.ParameterMode)", { $0.rawValue } as @MainActor @Sendable (IntentPerson.ParameterMode) -> String)
    } else {
        try обработать("AppIntents.IntentPerson.ParameterMode.rawValue(IntentPerson.ParameterMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1347(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.IntentPerson.ParameterMode.init(rawValue:String)", { IntentPerson.ParameterMode(rawValue: $0) } as @MainActor @Sendable (String) -> IntentPerson.ParameterMode?)
    } else {
        try обработать("AppIntents.IntentPerson.ParameterMode.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.IntentPerson.ParameterMode.rawValue(IntentPerson.ParameterMode)", { $0.rawValue } as @MainActor @Sendable (IntentPerson.ParameterMode) -> String)
    } else {
        try обработать("AppIntents.IntentPerson.ParameterMode.rawValue(IntentPerson.ParameterMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1350(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть1353(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть1356(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.StringSearchScope.freeformVideo()", { StringSearchScope.freeformVideo } as @Sendable () -> StringSearchScope)
    } else {
        try обработать("AppIntents.StringSearchScope.freeformVideo()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.StringSearchScope.rawValue(StringSearchScope)", { $0.rawValue } as @Sendable (StringSearchScope) -> String)
    } else {
        try обработать("AppIntents.StringSearchScope.rawValue(StringSearchScope)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1359(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.StringSearchScope.init(rawValue:String)", { StringSearchScope(rawValue: $0) } as @Sendable (String) -> StringSearchScope?)
    } else {
        try обработать("AppIntents.StringSearchScope.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.StringSearchScope.rawValue(StringSearchScope)", { $0.rawValue } as @Sendable (StringSearchScope) -> String)
    } else {
        try обработать("AppIntents.StringSearchScope.rawValue(StringSearchScope)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1362(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.VideoCategory.freeform()", { VideoCategory.freeform } as @Sendable () -> VideoCategory)
    } else {
        try обработать("AppIntents.VideoCategory.freeform()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.VideoCategory.rawValue(VideoCategory)", { $0.rawValue } as @Sendable (VideoCategory) -> String)
    } else {
        try обработать("AppIntents.VideoCategory.rawValue(VideoCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1365(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.VideoCategory.init(rawValue:String)", { VideoCategory(rawValue: $0) } as @Sendable (String) -> VideoCategory?)
    } else {
        try обработать("AppIntents.VideoCategory.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AppIntents.VideoCategory.rawValue(VideoCategory)", { $0.rawValue } as @Sendable (VideoCategory) -> String)
    } else {
        try обработать("AppIntents.VideoCategory.rawValue(VideoCategory)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
