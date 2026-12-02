// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import UserNotifications

extension КаталогAPI {
    mutating func б9810c87084ff8a55f03da72e() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UserNotifications.UNMutableNotificationContent.summaryArgument(UNMutableNotificationContent)", "String", "{ $0.summaryArgument } as @MainActor @Sendable (UNMutableNotificationContent) -> String", { $0.summaryArgument } as @MainActor @Sendable (UNMutableNotificationContent) -> String, главныйАктор: true)
        добавитьИзменение("UserNotifications.UNMutableNotificationContent.summaryArgument(UNMutableNotificationContent,String) set", "Void", "{ $0.summaryArgument = $1 } as @MainActor @Sendable (inout UNMutableNotificationContent, String) -> Void", { $0.summaryArgument = $1 } as @MainActor @Sendable (inout UNMutableNotificationContent, String) -> Void, главныйАктор: true)
        добавить("UserNotifications.UNMutableNotificationContent.summaryArgumentCount(UNMutableNotificationContent)", "Int", "{ $0.summaryArgumentCount } as @MainActor @Sendable (UNMutableNotificationContent) -> Int", { $0.summaryArgumentCount } as @MainActor @Sendable (UNMutableNotificationContent) -> Int, главныйАктор: true)
        добавитьИзменение("UserNotifications.UNMutableNotificationContent.summaryArgumentCount(UNMutableNotificationContent,Int) set", "Void", "{ $0.summaryArgumentCount = $1 } as @MainActor @Sendable (inout UNMutableNotificationContent, Int) -> Void", { $0.summaryArgumentCount = $1 } as @MainActor @Sendable (inout UNMutableNotificationContent, Int) -> Void, главныйАктор: true)
        добавить("UserNotifications.UNNotificationContent.summaryArgument(UNNotificationContent)", "String", "{ $0.summaryArgument } as @MainActor @Sendable (UNNotificationContent) -> String", { $0.summaryArgument } as @MainActor @Sendable (UNNotificationContent) -> String, главныйАктор: true)
        добавить("UserNotifications.UNNotificationContent.summaryArgumentCount(UNNotificationContent)", "Int", "{ $0.summaryArgumentCount } as @MainActor @Sendable (UNNotificationContent) -> Int", { $0.summaryArgumentCount } as @MainActor @Sendable (UNNotificationContent) -> Int, главныйАктор: true)
    }
}
