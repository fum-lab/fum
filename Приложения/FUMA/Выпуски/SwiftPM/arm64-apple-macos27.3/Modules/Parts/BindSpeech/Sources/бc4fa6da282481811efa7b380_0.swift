// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import Foundation
import Speech

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc4fa6da282481811efa7b380_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Speech.SFSpeechAudioBufferRecognitionRequest.appendAudioSampleBuffer(SFSpeechAudioBufferRecognitionRequest,CoreMedia.CMSampleBuffer)", "Void", "{ $0.appendAudioSampleBuffer($1) } as @MainActor @Sendable (SFSpeechAudioBufferRecognitionRequest, CoreMedia.CMSampleBuffer) -> Void", { $0.appendAudioSampleBuffer($1) } as @MainActor @Sendable (SFSpeechAudioBufferRecognitionRequest, CoreMedia.CMSampleBuffer) -> Void, зависимости: ["CoreMedia"], главныйАктор: true)
    }
}
#endif
