// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AudioToolbox
import CoreFoundation
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1305f5638c915b2dae8c8117_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AudioToolbox.kAudioComponentInstanceInvalidationNotification() get", "CoreFoundation.CFString", "{ AudioToolbox.kAudioComponentInstanceInvalidationNotification } as @MainActor @Sendable () -> CoreFoundation.CFString", { AudioToolbox.kAudioComponentInstanceInvalidationNotification } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("AudioToolbox.kAudioComponentRegistrationsChangedNotification() get", "CoreFoundation.CFString", "{ AudioToolbox.kAudioComponentRegistrationsChangedNotification } as @MainActor @Sendable () -> CoreFoundation.CFString", { AudioToolbox.kAudioComponentRegistrationsChangedNotification } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
