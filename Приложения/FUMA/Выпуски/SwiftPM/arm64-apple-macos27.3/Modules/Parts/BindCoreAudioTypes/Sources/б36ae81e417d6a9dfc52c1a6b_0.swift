// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreAudioTypes
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б36ae81e417d6a9dfc52c1a6b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreAudioTypes.kAudio_BadFilePathError() get", "Darwin.OSStatus", "{ CoreAudioTypes.kAudio_BadFilePathError } as @Sendable () -> Darwin.OSStatus", { CoreAudioTypes.kAudio_BadFilePathError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudioTypes.kAudio_FileNotFoundError() get", "Darwin.OSStatus", "{ CoreAudioTypes.kAudio_FileNotFoundError } as @Sendable () -> Darwin.OSStatus", { CoreAudioTypes.kAudio_FileNotFoundError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudioTypes.kAudio_FilePermissionError() get", "Darwin.OSStatus", "{ CoreAudioTypes.kAudio_FilePermissionError } as @Sendable () -> Darwin.OSStatus", { CoreAudioTypes.kAudio_FilePermissionError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudioTypes.kAudio_MemFullError() get", "Darwin.OSStatus", "{ CoreAudioTypes.kAudio_MemFullError } as @Sendable () -> Darwin.OSStatus", { CoreAudioTypes.kAudio_MemFullError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudioTypes.kAudio_NoError() get", "Darwin.OSStatus", "{ CoreAudioTypes.kAudio_NoError } as @Sendable () -> Darwin.OSStatus", { CoreAudioTypes.kAudio_NoError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudioTypes.kAudio_ParamError() get", "Darwin.OSStatus", "{ CoreAudioTypes.kAudio_ParamError } as @Sendable () -> Darwin.OSStatus", { CoreAudioTypes.kAudio_ParamError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudioTypes.kAudio_TooManyFilesOpenError() get", "Darwin.OSStatus", "{ CoreAudioTypes.kAudio_TooManyFilesOpenError } as @Sendable () -> Darwin.OSStatus", { CoreAudioTypes.kAudio_TooManyFilesOpenError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("CoreAudioTypes.kAudio_UnimplementedError() get", "Darwin.OSStatus", "{ CoreAudioTypes.kAudio_UnimplementedError } as @Sendable () -> Darwin.OSStatus", { CoreAudioTypes.kAudio_UnimplementedError } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
    }
}
#endif
