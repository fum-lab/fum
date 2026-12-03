// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import UserNotificationsUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б79f8c4d5bf6461cbdaf509d3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UserNotificationsUI.UNNotificationContentExtensionMediaPlayPauseButtonType.rawAttachmentValueRepresentation(UNNotificationContentExtensionMediaPlayPauseButtonType)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (UNNotificationContentExtensionMediaPlayPauseButtonType) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (UNNotificationContentExtensionMediaPlayPauseButtonType) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("UserNotificationsUI.UNNotificationContentExtensionResponseOption.rawAttachmentValueRepresentation(UNNotificationContentExtensionResponseOption)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (UNNotificationContentExtensionResponseOption) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (UNNotificationContentExtensionResponseOption) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
