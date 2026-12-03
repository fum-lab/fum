// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import SensitiveContentAnalysis

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1e96f591a1a37a210ef6c085_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysis.ContentType.rawAttachmentValueRepresentation(SCSensitivityAnalysis.ContentType)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCSensitivityAnalysis.ContentType) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCSensitivityAnalysis.ContentType) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.rawAttachmentValueRepresentation(SCSensitivityAnalysisPolicy)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCSensitivityAnalysisPolicy) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SCSensitivityAnalysisPolicy) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
