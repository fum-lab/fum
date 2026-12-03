// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import UserNotifications
@MainActor func часть18663(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNAlertStyle.alert()", { UNAlertStyle.alert } as @Sendable () -> UNAlertStyle)
    } else {
        try обработать("UserNotifications.UNAlertStyle.alert()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNAlertStyle.rawValue(UNAlertStyle)", { $0.rawValue } as @Sendable (UNAlertStyle) -> Int)
    } else {
        try обработать("UserNotifications.UNAlertStyle.rawValue(UNAlertStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18666(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNAlertStyle.init(rawValue:Int)", { UNAlertStyle(rawValue: $0) } as @Sendable (Int) -> UNAlertStyle?)
    } else {
        try обработать("UserNotifications.UNAlertStyle.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNAlertStyle.rawValue(UNAlertStyle)", { $0.rawValue } as @Sendable (UNAlertStyle) -> Int)
    } else {
        try обработать("UserNotifications.UNAlertStyle.rawValue(UNAlertStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18669(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNAuthorizationOptions.alert()", { UNAuthorizationOptions.alert } as @Sendable () -> UNAuthorizationOptions)
    } else {
        try обработать("UserNotifications.UNAuthorizationOptions.alert()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNAuthorizationOptions.rawValue(UNAuthorizationOptions)", { $0.rawValue } as @Sendable (UNAuthorizationOptions) -> UInt)
    } else {
        try обработать("UserNotifications.UNAuthorizationOptions.rawValue(UNAuthorizationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18672(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNAuthorizationOptions.init(rawValue:UInt)", { UNAuthorizationOptions(rawValue: $0) } as @Sendable (UInt) -> UNAuthorizationOptions)
    } else {
        try обработать("UserNotifications.UNAuthorizationOptions.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNAuthorizationOptions.rawValue(UNAuthorizationOptions)", { $0.rawValue } as @Sendable (UNAuthorizationOptions) -> UInt)
    } else {
        try обработать("UserNotifications.UNAuthorizationOptions.rawValue(UNAuthorizationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18675(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNAuthorizationStatus.authorized()", { UNAuthorizationStatus.authorized } as @Sendable () -> UNAuthorizationStatus)
    } else {
        try обработать("UserNotifications.UNAuthorizationStatus.authorized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNAuthorizationStatus.rawValue(UNAuthorizationStatus)", { $0.rawValue } as @Sendable (UNAuthorizationStatus) -> Int)
    } else {
        try обработать("UserNotifications.UNAuthorizationStatus.rawValue(UNAuthorizationStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18678(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNAuthorizationStatus.init(rawValue:Int)", { UNAuthorizationStatus(rawValue: $0) } as @Sendable (Int) -> UNAuthorizationStatus?)
    } else {
        try обработать("UserNotifications.UNAuthorizationStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNAuthorizationStatus.rawValue(UNAuthorizationStatus)", { $0.rawValue } as @Sendable (UNAuthorizationStatus) -> Int)
    } else {
        try обработать("UserNotifications.UNAuthorizationStatus.rawValue(UNAuthorizationStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18681(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNError.Code.attachmentCorrupt()", { UNError.Code.attachmentCorrupt } as @Sendable () -> UNError.Code)
    } else {
        try обработать("UserNotifications.UNError.Code.attachmentCorrupt()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNError.Code.rawValue(UNError.Code)", { $0.rawValue } as @Sendable (UNError.Code) -> Int)
    } else {
        try обработать("UserNotifications.UNError.Code.rawValue(UNError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18684(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNError.Code.init(rawValue:Int)", { UNError.Code(rawValue: $0) } as @Sendable (Int) -> UNError.Code?)
    } else {
        try обработать("UserNotifications.UNError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNError.Code.rawValue(UNError.Code)", { $0.rawValue } as @Sendable (UNError.Code) -> Int)
    } else {
        try обработать("UserNotifications.UNError.Code.rawValue(UNError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18687(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationActionOptions.authenticationRequired()", { UNNotificationActionOptions.authenticationRequired } as @Sendable () -> UNNotificationActionOptions)
    } else {
        try обработать("UserNotifications.UNNotificationActionOptions.authenticationRequired()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationActionOptions.rawValue(UNNotificationActionOptions)", { $0.rawValue } as @Sendable (UNNotificationActionOptions) -> UInt)
    } else {
        try обработать("UserNotifications.UNNotificationActionOptions.rawValue(UNNotificationActionOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18690(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationActionOptions.init(rawValue:UInt)", { UNNotificationActionOptions(rawValue: $0) } as @Sendable (UInt) -> UNNotificationActionOptions)
    } else {
        try обработать("UserNotifications.UNNotificationActionOptions.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationActionOptions.rawValue(UNNotificationActionOptions)", { $0.rawValue } as @Sendable (UNNotificationActionOptions) -> UInt)
    } else {
        try обработать("UserNotifications.UNNotificationActionOptions.rawValue(UNNotificationActionOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18693(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationCategoryOptions.customDismissAction()", { UNNotificationCategoryOptions.customDismissAction } as @Sendable () -> UNNotificationCategoryOptions)
    } else {
        try обработать("UserNotifications.UNNotificationCategoryOptions.customDismissAction()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationCategoryOptions.rawValue(UNNotificationCategoryOptions)", { $0.rawValue } as @Sendable (UNNotificationCategoryOptions) -> UInt)
    } else {
        try обработать("UserNotifications.UNNotificationCategoryOptions.rawValue(UNNotificationCategoryOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18696(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationCategoryOptions.init(rawValue:UInt)", { UNNotificationCategoryOptions(rawValue: $0) } as @Sendable (UInt) -> UNNotificationCategoryOptions)
    } else {
        try обработать("UserNotifications.UNNotificationCategoryOptions.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationCategoryOptions.rawValue(UNNotificationCategoryOptions)", { $0.rawValue } as @Sendable (UNNotificationCategoryOptions) -> UInt)
    } else {
        try обработать("UserNotifications.UNNotificationCategoryOptions.rawValue(UNNotificationCategoryOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18699(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationInterruptionLevel.active()", { UNNotificationInterruptionLevel.active } as @Sendable () -> UNNotificationInterruptionLevel)
    } else {
        try обработать("UserNotifications.UNNotificationInterruptionLevel.active()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationInterruptionLevel.rawValue(UNNotificationInterruptionLevel)", { $0.rawValue } as @Sendable (UNNotificationInterruptionLevel) -> UInt)
    } else {
        try обработать("UserNotifications.UNNotificationInterruptionLevel.rawValue(UNNotificationInterruptionLevel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18702(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationInterruptionLevel.init(rawValue:UInt)", { UNNotificationInterruptionLevel(rawValue: $0) } as @Sendable (UInt) -> UNNotificationInterruptionLevel?)
    } else {
        try обработать("UserNotifications.UNNotificationInterruptionLevel.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationInterruptionLevel.rawValue(UNNotificationInterruptionLevel)", { $0.rawValue } as @Sendable (UNNotificationInterruptionLevel) -> UInt)
    } else {
        try обработать("UserNotifications.UNNotificationInterruptionLevel.rawValue(UNNotificationInterruptionLevel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18705(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationPresentationOptions.badge()", { UNNotificationPresentationOptions.badge } as @Sendable () -> UNNotificationPresentationOptions)
    } else {
        try обработать("UserNotifications.UNNotificationPresentationOptions.badge()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationPresentationOptions.rawValue(UNNotificationPresentationOptions)", { $0.rawValue } as @Sendable (UNNotificationPresentationOptions) -> UInt)
    } else {
        try обработать("UserNotifications.UNNotificationPresentationOptions.rawValue(UNNotificationPresentationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18708(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationPresentationOptions.init(rawValue:UInt)", { UNNotificationPresentationOptions(rawValue: $0) } as @Sendable (UInt) -> UNNotificationPresentationOptions)
    } else {
        try обработать("UserNotifications.UNNotificationPresentationOptions.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationPresentationOptions.rawValue(UNNotificationPresentationOptions)", { $0.rawValue } as @Sendable (UNNotificationPresentationOptions) -> UInt)
    } else {
        try обработать("UserNotifications.UNNotificationPresentationOptions.rawValue(UNNotificationPresentationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18711(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationSetting.disabled()", { UNNotificationSetting.disabled } as @Sendable () -> UNNotificationSetting)
    } else {
        try обработать("UserNotifications.UNNotificationSetting.disabled()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationSetting.rawValue(UNNotificationSetting)", { $0.rawValue } as @Sendable (UNNotificationSetting) -> Int)
    } else {
        try обработать("UserNotifications.UNNotificationSetting.rawValue(UNNotificationSetting)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18714(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationSetting.init(rawValue:Int)", { UNNotificationSetting(rawValue: $0) } as @Sendable (Int) -> UNNotificationSetting?)
    } else {
        try обработать("UserNotifications.UNNotificationSetting.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationSetting.rawValue(UNNotificationSetting)", { $0.rawValue } as @Sendable (UNNotificationSetting) -> Int)
    } else {
        try обработать("UserNotifications.UNNotificationSetting.rawValue(UNNotificationSetting)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18717(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationSoundName.init(rawValue:String)", { UNNotificationSoundName(rawValue: $0) } as @Sendable (String) -> UNNotificationSoundName)
    } else {
        try обработать("UserNotifications.UNNotificationSoundName.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNNotificationSoundName.rawValue(UNNotificationSoundName)", { $0.rawValue } as @Sendable (UNNotificationSoundName) -> String)
    } else {
        try обработать("UserNotifications.UNNotificationSoundName.rawValue(UNNotificationSoundName)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18720(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNShowPreviewsSetting.always()", { UNShowPreviewsSetting.always } as @Sendable () -> UNShowPreviewsSetting)
    } else {
        try обработать("UserNotifications.UNShowPreviewsSetting.always()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNShowPreviewsSetting.rawValue(UNShowPreviewsSetting)", { $0.rawValue } as @Sendable (UNShowPreviewsSetting) -> Int)
    } else {
        try обработать("UserNotifications.UNShowPreviewsSetting.rawValue(UNShowPreviewsSetting)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть18723(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNShowPreviewsSetting.init(rawValue:Int)", { UNShowPreviewsSetting(rawValue: $0) } as @Sendable (Int) -> UNShowPreviewsSetting?)
    } else {
        try обработать("UserNotifications.UNShowPreviewsSetting.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "UserNotifications.UNShowPreviewsSetting.rawValue(UNShowPreviewsSetting)", { $0.rawValue } as @Sendable (UNShowPreviewsSetting) -> Int)
    } else {
        try обработать("UserNotifications.UNShowPreviewsSetting.rawValue(UNShowPreviewsSetting)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
