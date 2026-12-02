// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import UIKit
import UserNotifications

extension КаталогAPI {
    mutating func модуль572() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UIKit.UIScene.ConnectionOptions.notificationResponse(UIScene.ConnectionOptions)", "UserNotifications.UNNotificationResponse?", "{ $0.notificationResponse } as @MainActor @Sendable (UIScene.ConnectionOptions) -> UserNotifications.UNNotificationResponse?", { $0.notificationResponse } as @MainActor @Sendable (UIScene.ConnectionOptions) -> UserNotifications.UNNotificationResponse?, зависимости: ["UserNotifications"], главныйАктор: true)
    }
}
