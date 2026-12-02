// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import Foundation
import Speech

extension КаталогAPI {
    mutating func модуль656() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Speech.SFSpeechAudioBufferRecognitionRequest.appendAudioSampleBuffer(SFSpeechAudioBufferRecognitionRequest,CoreMedia.CMSampleBuffer)", "Void", "{ $0.appendAudioSampleBuffer($1) } as @MainActor @Sendable (SFSpeechAudioBufferRecognitionRequest, CoreMedia.CMSampleBuffer) -> Void", { $0.appendAudioSampleBuffer($1) } as @MainActor @Sendable (SFSpeechAudioBufferRecognitionRequest, CoreMedia.CMSampleBuffer) -> Void, зависимости: ["CoreMedia"], главныйАктор: true)
    }
}
