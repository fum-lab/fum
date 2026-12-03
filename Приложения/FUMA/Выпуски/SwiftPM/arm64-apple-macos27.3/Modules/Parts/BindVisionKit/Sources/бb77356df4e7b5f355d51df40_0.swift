// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import VisionKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb77356df4e7b5f355d51df40_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("VisionKit.ImageAnalysisOverlayView.InteractionTypes.rawAttachmentValueRepresentation(ImageAnalysisOverlayView.InteractionTypes)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ImageAnalysisOverlayView.InteractionTypes) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ImageAnalysisOverlayView.InteractionTypes) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
