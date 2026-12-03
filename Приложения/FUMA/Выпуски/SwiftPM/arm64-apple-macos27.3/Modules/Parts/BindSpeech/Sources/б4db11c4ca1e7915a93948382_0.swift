// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import Speech

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4db11c4ca1e7915a93948382_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Speech.CaptureInputSequenceProvider.captureAudioDataOutput(CaptureInputSequenceProvider)", "AVFoundation.AVCaptureAudioDataOutput", "{ $0.captureAudioDataOutput } as @MainActor @Sendable (CaptureInputSequenceProvider) -> AVFoundation.AVCaptureAudioDataOutput", { $0.captureAudioDataOutput } as @MainActor @Sendable (CaptureInputSequenceProvider) -> AVFoundation.AVCaptureAudioDataOutput, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
#endif
