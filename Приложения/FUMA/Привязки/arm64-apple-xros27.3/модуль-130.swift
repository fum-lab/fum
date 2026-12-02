// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreSpotlight
import CoreVideo
import Foundation
import FoundationModels

extension КаталогAPI {
    mutating func модуль130() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreSpotlight.SearchPipelineDataType.rawAttachmentValueRepresentation(SearchPipelineDataType)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SearchPipelineDataType) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SearchPipelineDataType) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo", "FoundationModels"], главныйАктор: true)
    }
}
