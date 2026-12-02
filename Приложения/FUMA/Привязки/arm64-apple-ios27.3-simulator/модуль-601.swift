// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SensorKit
import Speech

extension КаталогAPI {
    mutating func модуль601() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SensorKit.SRSpeechMetrics.speechRecognition(SRSpeechMetrics)", "Speech.SFSpeechRecognitionResult?", "{ $0.speechRecognition } as @MainActor @Sendable (SRSpeechMetrics) -> Speech.SFSpeechRecognitionResult?", { $0.speechRecognition } as @MainActor @Sendable (SRSpeechMetrics) -> Speech.SFSpeechRecognitionResult?, зависимости: ["Speech"], главныйАктор: true)
    }
}
