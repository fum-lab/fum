// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AudioToolbox
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б8af47589183af9cdb536d237_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AudioToolbox.kAUVoiceIOErr_UnexpectedNumberOfInputChannels() get", "Darwin.OSStatus", "{ AudioToolbox.kAUVoiceIOErr_UnexpectedNumberOfInputChannels } as @Sendable () -> Darwin.OSStatus", { AudioToolbox.kAUVoiceIOErr_UnexpectedNumberOfInputChannels } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("AudioToolbox.kCAClock_CannotSetTimeError() get", "Darwin.OSStatus", "{ AudioToolbox.kCAClock_CannotSetTimeError } as @Sendable () -> Darwin.OSStatus", { AudioToolbox.kCAClock_CannotSetTimeError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("AudioToolbox.kCAClock_InvalidPlayRateError() get", "Darwin.OSStatus", "{ AudioToolbox.kCAClock_InvalidPlayRateError } as @Sendable () -> Darwin.OSStatus", { AudioToolbox.kCAClock_InvalidPlayRateError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("AudioToolbox.kCAClock_InvalidPropertySizeError() get", "Darwin.OSStatus", "{ AudioToolbox.kCAClock_InvalidPropertySizeError } as @Sendable () -> Darwin.OSStatus", { AudioToolbox.kCAClock_InvalidPropertySizeError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("AudioToolbox.kCAClock_InvalidSMPTEFormatError() get", "Darwin.OSStatus", "{ AudioToolbox.kCAClock_InvalidSMPTEFormatError } as @Sendable () -> Darwin.OSStatus", { AudioToolbox.kCAClock_InvalidSMPTEFormatError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("AudioToolbox.kCAClock_InvalidSMPTEOffsetError() get", "Darwin.OSStatus", "{ AudioToolbox.kCAClock_InvalidSMPTEOffsetError } as @Sendable () -> Darwin.OSStatus", { AudioToolbox.kCAClock_InvalidSMPTEOffsetError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("AudioToolbox.kCAClock_InvalidSyncModeError() get", "Darwin.OSStatus", "{ AudioToolbox.kCAClock_InvalidSyncModeError } as @Sendable () -> Darwin.OSStatus", { AudioToolbox.kCAClock_InvalidSyncModeError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("AudioToolbox.kCAClock_InvalidSyncSourceError() get", "Darwin.OSStatus", "{ AudioToolbox.kCAClock_InvalidSyncSourceError } as @Sendable () -> Darwin.OSStatus", { AudioToolbox.kCAClock_InvalidSyncSourceError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("AudioToolbox.kCAClock_InvalidTimeFormatError() get", "Darwin.OSStatus", "{ AudioToolbox.kCAClock_InvalidTimeFormatError } as @Sendable () -> Darwin.OSStatus", { AudioToolbox.kCAClock_InvalidTimeFormatError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("AudioToolbox.kCAClock_InvalidTimebaseError() get", "Darwin.OSStatus", "{ AudioToolbox.kCAClock_InvalidTimebaseError } as @Sendable () -> Darwin.OSStatus", { AudioToolbox.kCAClock_InvalidTimebaseError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("AudioToolbox.kCAClock_InvalidTimebaseSourceError() get", "Darwin.OSStatus", "{ AudioToolbox.kCAClock_InvalidTimebaseSourceError } as @Sendable () -> Darwin.OSStatus", { AudioToolbox.kCAClock_InvalidTimebaseSourceError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("AudioToolbox.kCAClock_InvalidUnitError() get", "Darwin.OSStatus", "{ AudioToolbox.kCAClock_InvalidUnitError } as @Sendable () -> Darwin.OSStatus", { AudioToolbox.kCAClock_InvalidUnitError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("AudioToolbox.kCAClock_UnknownPropertyError() get", "Darwin.OSStatus", "{ AudioToolbox.kCAClock_UnknownPropertyError } as @Sendable () -> Darwin.OSStatus", { AudioToolbox.kCAClock_UnknownPropertyError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
    }
}
#endif
