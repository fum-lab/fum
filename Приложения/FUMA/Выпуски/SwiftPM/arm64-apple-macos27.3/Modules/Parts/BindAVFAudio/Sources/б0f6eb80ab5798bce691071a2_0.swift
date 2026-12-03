// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0f6eb80ab5798bce691071a2_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFAudio.AVAudioEngineManualRenderingError.init(rawValue:Darwin.OSStatus)", "AVAudioEngineManualRenderingError?", "{ AVAudioEngineManualRenderingError(rawValue: $0) } as @Sendable (Darwin.OSStatus) -> AVAudioEngineManualRenderingError?", { AVAudioEngineManualRenderingError(rawValue: $0) } as @Sendable (Darwin.OSStatus) -> AVAudioEngineManualRenderingError?, зависимости: ["Darwin"])
    }
}
#endif
