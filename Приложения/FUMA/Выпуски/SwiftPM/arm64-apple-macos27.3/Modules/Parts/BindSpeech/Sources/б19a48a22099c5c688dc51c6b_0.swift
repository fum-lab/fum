// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import Foundation
import Speech

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б19a48a22099c5c688dc51c6b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Speech.AnalyzerInput.bufferFormat(AnalyzerInput)", "AVFAudio.AVAudioFormat", "{ $0.bufferFormat } as @Sendable (AnalyzerInput) -> AVFAudio.AVAudioFormat", { $0.bufferFormat } as @Sendable (AnalyzerInput) -> AVFAudio.AVAudioFormat, зависимости: ["AVFAudio"])
        добавить("Speech.AnalyzerInput.init(buffer:AVFAudio.AVAudioPCMBuffer)", "AnalyzerInput", "{ AnalyzerInput(buffer: $0) } as @MainActor @Sendable (AVFAudio.AVAudioPCMBuffer) -> AnalyzerInput", { AnalyzerInput(buffer: $0) } as @MainActor @Sendable (AVFAudio.AVAudioPCMBuffer) -> AnalyzerInput, зависимости: ["AVFAudio"], главныйАктор: true)
        добавить("Speech.AnalyzerInputConverter.convert(AnalyzerInputConverter,AVFAudio.AVAudioBuffer,AVFAudio.AVAudioTime?) throws", "[AnalyzerInput]", "{ try $0.convert($1, at: $2) } as @MainActor @Sendable (AnalyzerInputConverter, AVFAudio.AVAudioBuffer, AVFAudio.AVAudioTime?) throws -> [AnalyzerInput]", { try $0.convert($1, at: $2) } as @MainActor @Sendable (AnalyzerInputConverter, AVFAudio.AVAudioBuffer, AVFAudio.AVAudioTime?) throws -> [AnalyzerInput], зависимости: ["AVFAudio"], главныйАктор: true)
        добавитьОжидание("Speech.SpeechAnalyzer.prepareToAnalyze(SpeechAnalyzer,AVFAudio.AVAudioFormat?) async throws", "Void", "{ try await $0.prepareToAnalyze(in: $1) } as @Sendable (SpeechAnalyzer, AVFAudio.AVAudioFormat?) async throws -> Void", { try await $0.prepareToAnalyze(in: $1) } as @Sendable (SpeechAnalyzer, AVFAudio.AVAudioFormat?) async throws -> Void, зависимости: ["AVFAudio"])
        добавитьОжидание("Speech.SpeechAnalyzer.start(SpeechAnalyzer,AVFAudio.AVAudioFile,Bool) async throws", "Void", "{ try await $0.start(inputAudioFile: $1, finishAfterFile: $2) } as @Sendable (SpeechAnalyzer, AVFAudio.AVAudioFile, Bool) async throws -> Void", { try await $0.start(inputAudioFile: $1, finishAfterFile: $2) } as @Sendable (SpeechAnalyzer, AVFAudio.AVAudioFile, Bool) async throws -> Void, зависимости: ["AVFAudio"])
        добавить("Speech.SpeechDetector.availableCompatibleAudioFormats(SpeechDetector)", "[AVFAudio.AVAudioFormat]", "{ $0.availableCompatibleAudioFormats } as @Sendable (SpeechDetector) -> [AVFAudio.AVAudioFormat]", { $0.availableCompatibleAudioFormats } as @Sendable (SpeechDetector) -> [AVFAudio.AVAudioFormat], зависимости: ["AVFAudio"])
        добавитьОжидание("Speech.SpeechTranscriber.availableCompatibleAudioFormats(SpeechTranscriber) async", "[AVFAudio.AVAudioFormat]", "{ await $0.availableCompatibleAudioFormats } as @Sendable (SpeechTranscriber) async -> [AVFAudio.AVAudioFormat]", { await $0.availableCompatibleAudioFormats } as @Sendable (SpeechTranscriber) async -> [AVFAudio.AVAudioFormat], зависимости: ["AVFAudio"])
    }
}
#endif
