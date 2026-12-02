// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Intents
import UserNotifications

extension КаталогAPI {
    mutating func модуль579() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UserNotifications.UNNotificationAttributedMessageContext.init(sendMessageIntent:Intents.INSendMessageIntent,attributedContent:Foundation.NSAttributedString)", "UNNotificationAttributedMessageContext", "{ UNNotificationAttributedMessageContext(sendMessageIntent: $0, attributedContent: $1) } as @MainActor @Sendable (Intents.INSendMessageIntent, Foundation.NSAttributedString) -> UNNotificationAttributedMessageContext", { UNNotificationAttributedMessageContext(sendMessageIntent: $0, attributedContent: $1) } as @MainActor @Sendable (Intents.INSendMessageIntent, Foundation.NSAttributedString) -> UNNotificationAttributedMessageContext, зависимости: ["Intents"], главныйАктор: true)
    }
}
