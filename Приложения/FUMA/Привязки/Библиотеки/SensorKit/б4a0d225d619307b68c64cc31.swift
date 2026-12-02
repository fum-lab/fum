// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SensorKit
import SoundAnalysis

extension КаталогAPI {
    mutating func б4a0d225d619307b68c64cc31() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SensorKit.SRSpeechMetrics.soundClassification(SRSpeechMetrics)", "SoundAnalysis.SNClassificationResult?", "{ $0.soundClassification } as @MainActor @Sendable (SRSpeechMetrics) -> SoundAnalysis.SNClassificationResult?", { $0.soundClassification } as @MainActor @Sendable (SRSpeechMetrics) -> SoundAnalysis.SNClassificationResult?, зависимости: ["SoundAnalysis"], главныйАктор: true)
    }
}
