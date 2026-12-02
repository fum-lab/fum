// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import UserNotifications
import UserNotificationsUI

extension КаталогAPI {
    mutating func бb40bb6434d8bde0bc9d8151a() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UserNotificationsUI.NSExtensionContext.notificationActions(Foundation.NSExtensionContext)", "[UserNotifications.UNNotificationAction]", "{ $0.notificationActions } as @MainActor @Sendable (Foundation.NSExtensionContext) -> [UserNotifications.UNNotificationAction]", { $0.notificationActions } as @MainActor @Sendable (Foundation.NSExtensionContext) -> [UserNotifications.UNNotificationAction], зависимости: ["UserNotifications"], главныйАктор: true)
        добавитьИзменение("UserNotificationsUI.NSExtensionContext.notificationActions(Foundation.NSExtensionContext,[UserNotifications.UNNotificationAction]) set", "Void", "{ $0.notificationActions = $1 } as @MainActor @Sendable (inout Foundation.NSExtensionContext, [UserNotifications.UNNotificationAction]) -> Void", { $0.notificationActions = $1 } as @MainActor @Sendable (inout Foundation.NSExtensionContext, [UserNotifications.UNNotificationAction]) -> Void, зависимости: ["UserNotifications"], главныйАктор: true)
    }
}
