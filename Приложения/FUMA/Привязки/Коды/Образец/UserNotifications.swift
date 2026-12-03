// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import UserNotifications

@MainActor func примерUserNotifications(_ числа: inout [String: String]) {
    числа["UserNotifications.UNAlertStyle.init(rawValue:Int)"] = String(UNAlertStyle.alert.rawValue as Int)
    числа["UserNotifications.UNAuthorizationOptions.init(rawValue:UInt)"] = String(UNAuthorizationOptions.alert.rawValue as UInt)
    числа["UserNotifications.UNAuthorizationStatus.init(rawValue:Int)"] = String(UNAuthorizationStatus.authorized.rawValue as Int)
    числа["UserNotifications.UNError.Code.init(rawValue:Int)"] = String(UNError.Code.attachmentCorrupt.rawValue as Int)
    числа["UserNotifications.UNNotificationActionOptions.init(rawValue:UInt)"] = String(UNNotificationActionOptions.authenticationRequired.rawValue as UInt)
    числа["UserNotifications.UNNotificationCategoryOptions.init(rawValue:UInt)"] = String(UNNotificationCategoryOptions.customDismissAction.rawValue as UInt)
    числа["UserNotifications.UNNotificationInterruptionLevel.init(rawValue:UInt)"] = String(UNNotificationInterruptionLevel.active.rawValue as UInt)
    числа["UserNotifications.UNNotificationPresentationOptions.init(rawValue:UInt)"] = String(UNNotificationPresentationOptions.badge.rawValue as UInt)
    числа["UserNotifications.UNNotificationSetting.init(rawValue:Int)"] = String(UNNotificationSetting.disabled.rawValue as Int)
    числа["UserNotifications.UNShowPreviewsSetting.init(rawValue:Int)"] = String(UNShowPreviewsSetting.always.rawValue as Int)
}
