// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import SpatialPreview
import USDKit

extension КаталогAPI {
    mutating func модуль722() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SpatialPreview.USDPreviewSession.OptimizationSteps.rawAttachmentValueRepresentation(USDPreviewSession.OptimizationSteps)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (USDPreviewSession.OptimizationSteps) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (USDPreviewSession.OptimizationSteps) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo", "USDKit"], главныйАктор: true)
        добавить("SpatialPreview.USDPreviewSession.SpatialViewerOptions.rawAttachmentValueRepresentation(USDPreviewSession.SpatialViewerOptions)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (USDPreviewSession.SpatialViewerOptions) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (USDPreviewSession.SpatialViewerOptions) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo", "USDKit"], главныйАктор: true)
    }
}
