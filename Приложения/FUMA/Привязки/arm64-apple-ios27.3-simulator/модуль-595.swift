// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import SensitiveContentAnalysis

extension КаталогAPI {
    mutating func модуль595() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysis.ContentType.rawAttachmentValueRepresentation(SCSensitivityAnalysis.ContentType)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCSensitivityAnalysis.ContentType) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCSensitivityAnalysis.ContentType) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.rawAttachmentValueRepresentation(SCSensitivityAnalysisPolicy)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCSensitivityAnalysisPolicy) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCSensitivityAnalysisPolicy) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("SensitiveContentAnalysis.SCVideoStreamAnalyzer.StreamDirection.rawAttachmentValueRepresentation(SCVideoStreamAnalyzer.StreamDirection)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCVideoStreamAnalyzer.StreamDirection) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCVideoStreamAnalyzer.StreamDirection) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
