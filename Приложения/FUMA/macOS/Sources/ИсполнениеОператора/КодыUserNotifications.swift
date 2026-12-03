// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import UserNotifications

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыUserNotifications() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("UserNotifications.UNAlertStyle.rawValue(UNAlertStyle)", "Int", "{ $0.rawValue } as @Sendable (UNAlertStyle) -> Int", { $0.rawValue } as @Sendable (UNAlertStyle) -> Int)
        добавить("UserNotifications.UNAuthorizationOptions.rawValue(UNAuthorizationOptions)", "UInt", "{ $0.rawValue } as @Sendable (UNAuthorizationOptions) -> UInt", { $0.rawValue } as @Sendable (UNAuthorizationOptions) -> UInt)
        добавить("UserNotifications.UNAuthorizationStatus.rawValue(UNAuthorizationStatus)", "Int", "{ $0.rawValue } as @Sendable (UNAuthorizationStatus) -> Int", { $0.rawValue } as @Sendable (UNAuthorizationStatus) -> Int)
        добавить("UserNotifications.UNError.Code.rawValue(UNError.Code)", "Int", "{ $0.rawValue } as @Sendable (UNError.Code) -> Int", { $0.rawValue } as @Sendable (UNError.Code) -> Int)
        добавить("UserNotifications.UNNotificationActionOptions.rawValue(UNNotificationActionOptions)", "UInt", "{ $0.rawValue } as @Sendable (UNNotificationActionOptions) -> UInt", { $0.rawValue } as @Sendable (UNNotificationActionOptions) -> UInt)
        добавить("UserNotifications.UNNotificationCategoryOptions.rawValue(UNNotificationCategoryOptions)", "UInt", "{ $0.rawValue } as @Sendable (UNNotificationCategoryOptions) -> UInt", { $0.rawValue } as @Sendable (UNNotificationCategoryOptions) -> UInt)
        добавить("UserNotifications.UNNotificationInterruptionLevel.rawValue(UNNotificationInterruptionLevel)", "UInt", "{ $0.rawValue } as @Sendable (UNNotificationInterruptionLevel) -> UInt", { $0.rawValue } as @Sendable (UNNotificationInterruptionLevel) -> UInt)
        добавить("UserNotifications.UNNotificationPresentationOptions.rawValue(UNNotificationPresentationOptions)", "UInt", "{ $0.rawValue } as @Sendable (UNNotificationPresentationOptions) -> UInt", { $0.rawValue } as @Sendable (UNNotificationPresentationOptions) -> UInt)
        добавить("UserNotifications.UNNotificationSetting.rawValue(UNNotificationSetting)", "Int", "{ $0.rawValue } as @Sendable (UNNotificationSetting) -> Int", { $0.rawValue } as @Sendable (UNNotificationSetting) -> Int)
        добавить("UserNotifications.UNNotificationSoundName.rawValue(UNNotificationSoundName)", "String", "{ $0.rawValue } as @Sendable (UNNotificationSoundName) -> String", { $0.rawValue } as @Sendable (UNNotificationSoundName) -> String)
        добавить("UserNotifications.UNShowPreviewsSetting.rawValue(UNShowPreviewsSetting)", "Int", "{ $0.rawValue } as @Sendable (UNShowPreviewsSetting) -> Int", { $0.rawValue } as @Sendable (UNShowPreviewsSetting) -> Int)
    }
}
#endif
