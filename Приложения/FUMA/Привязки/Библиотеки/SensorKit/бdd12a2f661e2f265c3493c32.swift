// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SensorKit
import Speech

extension КаталогAPI {
    mutating func бdd12a2f661e2f265c3493c32() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SensorKit.SRSpeechMetrics.speechRecognition(SRSpeechMetrics)", "Speech.SFSpeechRecognitionResult?", "{ $0.speechRecognition } as @MainActor @Sendable (SRSpeechMetrics) -> Speech.SFSpeechRecognitionResult?", { $0.speechRecognition } as @MainActor @Sendable (SRSpeechMetrics) -> Speech.SFSpeechRecognitionResult?, зависимости: ["Speech"], главныйАктор: true)
    }
}
