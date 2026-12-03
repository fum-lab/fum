// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreAudio
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa3543fc6ac29dfd25b188ce3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreAudio.AudioHardwareDestroyAggregateDevice(AudioObjectID)", "Darwin.OSStatus", "CoreAudio.AudioHardwareDestroyAggregateDevice as @Sendable (AudioObjectID) -> Darwin.OSStatus", CoreAudio.AudioHardwareDestroyAggregateDevice as @Sendable (AudioObjectID) -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudio.AudioHardwareDestroyProcessTap(AudioObjectID)", "Darwin.OSStatus", "CoreAudio.AudioHardwareDestroyProcessTap as @Sendable (AudioObjectID) -> Darwin.OSStatus", CoreAudio.AudioHardwareDestroyProcessTap as @Sendable (AudioObjectID) -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudio.AudioHardwareError.error(AudioHardwareError)", "Darwin.OSStatus", "{ $0.error } as @Sendable (AudioHardwareError) -> Darwin.OSStatus", { $0.error } as @Sendable (AudioHardwareError) -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudio.AudioHardwareError.init(Darwin.OSStatus)", "AudioHardwareError", "{ AudioHardwareError($0) } as @Sendable (Darwin.OSStatus) -> AudioHardwareError", { AudioHardwareError($0) } as @Sendable (Darwin.OSStatus) -> AudioHardwareError, зависимости: ["Darwin"])
        добавить("CoreAudio.AudioHardwareUnload()", "Darwin.OSStatus", "CoreAudio.AudioHardwareUnload as @Sendable () -> Darwin.OSStatus", CoreAudio.AudioHardwareUnload as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudio.kAudioDevicePermissionsError() get", "Darwin.OSStatus", "{ CoreAudio.kAudioDevicePermissionsError } as @Sendable () -> Darwin.OSStatus", { CoreAudio.kAudioDevicePermissionsError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudio.kAudioDeviceUnsupportedFormatError() get", "Darwin.OSStatus", "{ CoreAudio.kAudioDeviceUnsupportedFormatError } as @Sendable () -> Darwin.OSStatus", { CoreAudio.kAudioDeviceUnsupportedFormatError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudio.kAudioHardwareBadDeviceError() get", "Darwin.OSStatus", "{ CoreAudio.kAudioHardwareBadDeviceError } as @Sendable () -> Darwin.OSStatus", { CoreAudio.kAudioHardwareBadDeviceError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudio.kAudioHardwareBadObjectError() get", "Darwin.OSStatus", "{ CoreAudio.kAudioHardwareBadObjectError } as @Sendable () -> Darwin.OSStatus", { CoreAudio.kAudioHardwareBadObjectError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudio.kAudioHardwareBadPropertySizeError() get", "Darwin.OSStatus", "{ CoreAudio.kAudioHardwareBadPropertySizeError } as @Sendable () -> Darwin.OSStatus", { CoreAudio.kAudioHardwareBadPropertySizeError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudio.kAudioHardwareBadStreamError() get", "Darwin.OSStatus", "{ CoreAudio.kAudioHardwareBadStreamError } as @Sendable () -> Darwin.OSStatus", { CoreAudio.kAudioHardwareBadStreamError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudio.kAudioHardwareIllegalOperationError() get", "Darwin.OSStatus", "{ CoreAudio.kAudioHardwareIllegalOperationError } as @Sendable () -> Darwin.OSStatus", { CoreAudio.kAudioHardwareIllegalOperationError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudio.kAudioHardwareNoError() get", "Darwin.OSStatus", "{ CoreAudio.kAudioHardwareNoError } as @Sendable () -> Darwin.OSStatus", { CoreAudio.kAudioHardwareNoError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudio.kAudioHardwareNotReadyError() get", "Darwin.OSStatus", "{ CoreAudio.kAudioHardwareNotReadyError } as @Sendable () -> Darwin.OSStatus", { CoreAudio.kAudioHardwareNotReadyError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudio.kAudioHardwareNotRunningError() get", "Darwin.OSStatus", "{ CoreAudio.kAudioHardwareNotRunningError } as @Sendable () -> Darwin.OSStatus", { CoreAudio.kAudioHardwareNotRunningError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudio.kAudioHardwareUnknownPropertyError() get", "Darwin.OSStatus", "{ CoreAudio.kAudioHardwareUnknownPropertyError } as @Sendable () -> Darwin.OSStatus", { CoreAudio.kAudioHardwareUnknownPropertyError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudio.kAudioHardwareUnspecifiedError() get", "Darwin.OSStatus", "{ CoreAudio.kAudioHardwareUnspecifiedError } as @Sendable () -> Darwin.OSStatus", { CoreAudio.kAudioHardwareUnspecifiedError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudio.kAudioHardwareUnsupportedOperationError() get", "Darwin.OSStatus", "{ CoreAudio.kAudioHardwareUnsupportedOperationError } as @Sendable () -> Darwin.OSStatus", { CoreAudio.kAudioHardwareUnsupportedOperationError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
    }
}
#endif
