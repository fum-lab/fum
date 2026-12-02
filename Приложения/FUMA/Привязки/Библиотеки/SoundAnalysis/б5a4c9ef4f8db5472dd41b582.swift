// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import SoundAnalysis

extension КаталогAPI {
    mutating func б5a4c9ef4f8db5472dd41b582() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SoundAnalysis.SNClassifierIdentifier.rawAttachmentValueRepresentation(SNClassifierIdentifier)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SNClassifierIdentifier) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SNClassifierIdentifier) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("SoundAnalysis.SNError.Code.rawAttachmentValueRepresentation(SNError.Code)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SNError.Code) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SNError.Code) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
