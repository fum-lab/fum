// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AudioToolbox
import Darwin
import Foundation

extension КаталогAPI {
    mutating func бe524cd8c9aa3e2eb5db154a4() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AudioToolbox.kAudioConverterErr_HardwareInUse() get", "Darwin.OSStatus", "{ AudioToolbox.kAudioConverterErr_HardwareInUse } as @Sendable () -> Darwin.OSStatus", { AudioToolbox.kAudioConverterErr_HardwareInUse } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("AudioToolbox.kAudioConverterErr_NoHardwarePermission() get", "Darwin.OSStatus", "{ AudioToolbox.kAudioConverterErr_NoHardwarePermission } as @Sendable () -> Darwin.OSStatus", { AudioToolbox.kAudioConverterErr_NoHardwarePermission } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("AudioToolbox.kExtAudioFileError_CodecUnavailableInputConsumed() get", "Darwin.OSStatus", "{ AudioToolbox.kExtAudioFileError_CodecUnavailableInputConsumed } as @Sendable () -> Darwin.OSStatus", { AudioToolbox.kExtAudioFileError_CodecUnavailableInputConsumed } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("AudioToolbox.kExtAudioFileError_CodecUnavailableInputNotConsumed() get", "Darwin.OSStatus", "{ AudioToolbox.kExtAudioFileError_CodecUnavailableInputNotConsumed } as @Sendable () -> Darwin.OSStatus", { AudioToolbox.kExtAudioFileError_CodecUnavailableInputNotConsumed } as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
    }
}
