// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import Foundation
import Speech

extension КаталогAPI {
    mutating func б11c45dcb45f7b65c3314e666() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("Speech.DictationTranscriber.availableCompatibleAudioFormats(DictationTranscriber) async", "[AVFAudio.AVAudioFormat]", "{ await $0.availableCompatibleAudioFormats } as @Sendable (DictationTranscriber) async -> [AVFAudio.AVAudioFormat]", { await $0.availableCompatibleAudioFormats } as @Sendable (DictationTranscriber) async -> [AVFAudio.AVAudioFormat], зависимости: ["AVFAudio"])
        добавить("Speech.SFSpeechAudioBufferRecognitionRequest.append(SFSpeechAudioBufferRecognitionRequest,AVFAudio.AVAudioPCMBuffer)", "Void", "{ $0.append($1) } as @MainActor @Sendable (SFSpeechAudioBufferRecognitionRequest, AVFAudio.AVAudioPCMBuffer) -> Void", { $0.append($1) } as @MainActor @Sendable (SFSpeechAudioBufferRecognitionRequest, AVFAudio.AVAudioPCMBuffer) -> Void, зависимости: ["AVFAudio"], главныйАктор: true)
        добавить("Speech.SFSpeechAudioBufferRecognitionRequest.nativeAudioFormat(SFSpeechAudioBufferRecognitionRequest)", "AVFAudio.AVAudioFormat", "{ $0.nativeAudioFormat } as @MainActor @Sendable (SFSpeechAudioBufferRecognitionRequest) -> AVFAudio.AVAudioFormat", { $0.nativeAudioFormat } as @MainActor @Sendable (SFSpeechAudioBufferRecognitionRequest) -> AVFAudio.AVAudioFormat, зависимости: ["AVFAudio"], главныйАктор: true)
    }
}
