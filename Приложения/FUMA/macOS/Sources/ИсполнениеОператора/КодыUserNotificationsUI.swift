// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import UserNotificationsUI

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыUserNotificationsUI() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("UserNotificationsUI.UNNotificationContentExtensionMediaPlayPauseButtonType.rawValue(UNNotificationContentExtensionMediaPlayPauseButtonType)", "UInt", "{ $0.rawValue } as @Sendable (UNNotificationContentExtensionMediaPlayPauseButtonType) -> UInt", { $0.rawValue } as @Sendable (UNNotificationContentExtensionMediaPlayPauseButtonType) -> UInt)
        добавить("UserNotificationsUI.UNNotificationContentExtensionResponseOption.rawValue(UNNotificationContentExtensionResponseOption)", "UInt", "{ $0.rawValue } as @Sendable (UNNotificationContentExtensionResponseOption) -> UInt", { $0.rawValue } as @Sendable (UNNotificationContentExtensionResponseOption) -> UInt)
    }
}
#endif
