// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import VisionKit

extension КаталогAPI {
    mutating func модуль600() {
        часть0()
    }

    private mutating func часть0() {
        добавить("VisionKit.CameraRegionView.PixelBufferProcessingContext.pixelBuffer(CameraRegionView.PixelBufferProcessingContext)", "CoreVideo.CVReadOnlyPixelBuffer", "{ $0.pixelBuffer } as @MainActor @Sendable (CameraRegionView.PixelBufferProcessingContext) -> CoreVideo.CVReadOnlyPixelBuffer", { $0.pixelBuffer } as @MainActor @Sendable (CameraRegionView.PixelBufferProcessingContext) -> CoreVideo.CVReadOnlyPixelBuffer, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("VisionKit.ImageAnalysisInteraction.InteractionTypes.rawAttachmentValueRepresentation(ImageAnalysisInteraction.InteractionTypes)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ImageAnalysisInteraction.InteractionTypes) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ImageAnalysisInteraction.InteractionTypes) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("VisionKit.ImageAnalyzer.AnalysisTypes.rawAttachmentValueRepresentation(ImageAnalyzer.AnalysisTypes)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ImageAnalyzer.AnalysisTypes) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ImageAnalyzer.AnalysisTypes) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
