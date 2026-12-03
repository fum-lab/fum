// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import UserNotifications

@MainActor func примерUserNotifications(_ значения: inout [String: String]) {
    значения["UserNotifications.UNAlertStyle.init(rawValue:Int)"] = String(UNAlertStyle.alert.rawValue as Int)
    значения["UserNotifications.UNAuthorizationOptions.init(rawValue:UInt)"] = String(UNAuthorizationOptions.alert.rawValue as UInt)
    значения["UserNotifications.UNAuthorizationStatus.init(rawValue:Int)"] = String(UNAuthorizationStatus.authorized.rawValue as Int)
    значения["UserNotifications.UNError.Code.init(rawValue:Int)"] = String(UNError.Code.attachmentCorrupt.rawValue as Int)
    значения["UserNotifications.UNNotificationActionOptions.init(rawValue:UInt)"] = String(UNNotificationActionOptions.authenticationRequired.rawValue as UInt)
    значения["UserNotifications.UNNotificationCategoryOptions.init(rawValue:UInt)"] = String(UNNotificationCategoryOptions.customDismissAction.rawValue as UInt)
    значения["UserNotifications.UNNotificationInterruptionLevel.init(rawValue:UInt)"] = String(UNNotificationInterruptionLevel.active.rawValue as UInt)
    значения["UserNotifications.UNNotificationPresentationOptions.init(rawValue:UInt)"] = String(UNNotificationPresentationOptions.badge.rawValue as UInt)
    значения["UserNotifications.UNNotificationSetting.init(rawValue:Int)"] = String(UNNotificationSetting.disabled.rawValue as Int)
    значения["UserNotifications.UNNotificationSoundName.init(rawValue:String)"] = подобрать { (n: String) -> String? in UNNotificationSoundName(rawValue: n).rawValue }
    значения["UserNotifications.UNShowPreviewsSetting.init(rawValue:Int)"] = String(UNShowPreviewsSetting.always.rawValue as Int)
}
