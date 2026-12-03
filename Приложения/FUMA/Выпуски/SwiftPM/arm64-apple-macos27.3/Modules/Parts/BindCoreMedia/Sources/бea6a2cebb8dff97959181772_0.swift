// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import CoreMedia
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бea6a2cebb8dff97959181772_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMedia.kCMGenlockClockNotificationPayload_AnyDisplayIsSynchronizedToLockedGenlockSignal() get", "CoreFoundation.CFString", "{ CoreMedia.kCMGenlockClockNotificationPayload_AnyDisplayIsSynchronizedToLockedGenlockSignal } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreMedia.kCMGenlockClockNotificationPayload_AnyDisplayIsSynchronizedToLockedGenlockSignal } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreMedia.kCMGenlockClockNotification_DisplayGenlockModeChanged() get", "CoreFoundation.CFString", "{ CoreMedia.kCMGenlockClockNotification_DisplayGenlockModeChanged } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreMedia.kCMGenlockClockNotification_DisplayGenlockModeChanged } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CoreMedia.kCMSampleAttachmentKey_PostDecodeProcessingMetadata() get", "CoreFoundation.CFString", "{ CoreMedia.kCMSampleAttachmentKey_PostDecodeProcessingMetadata } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreMedia.kCMSampleAttachmentKey_PostDecodeProcessingMetadata } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
