// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import SpatialPreview
import USDKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б97de4dc4b59f25c244e9222f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SpatialPreview.USDPreviewSession.OptimizationSteps.rawAttachmentValueRepresentation(USDPreviewSession.OptimizationSteps)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (USDPreviewSession.OptimizationSteps) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (USDPreviewSession.OptimizationSteps) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo", "USDKit"], главныйАктор: true)
        добавить("SpatialPreview.USDPreviewSession.SpatialViewerOptions.rawAttachmentValueRepresentation(USDPreviewSession.SpatialViewerOptions)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (USDPreviewSession.SpatialViewerOptions) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (USDPreviewSession.SpatialViewerOptions) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo", "USDKit"], главныйАктор: true)
    }
}
#endif
