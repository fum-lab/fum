// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Intents
import UserNotifications

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0f3654a304101f867e53be3a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UserNotifications.UNNotificationAttributedMessageContext.init(sendMessageIntent:Intents.INSendMessageIntent,attributedContent:Foundation.NSAttributedString)", "UNNotificationAttributedMessageContext", "{ UNNotificationAttributedMessageContext(sendMessageIntent: $0, attributedContent: $1) } as @MainActor @Sendable (Intents.INSendMessageIntent, Foundation.NSAttributedString) -> UNNotificationAttributedMessageContext", { UNNotificationAttributedMessageContext(sendMessageIntent: $0, attributedContent: $1) } as @MainActor @Sendable (Intents.INSendMessageIntent, Foundation.NSAttributedString) -> UNNotificationAttributedMessageContext, зависимости: ["Intents"], главныйАктор: true)
    }
}
#endif
