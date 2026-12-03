// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVKit
import CoreVideo
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc9cd7ea50f66349531d3a314_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVKit.AVLegibleMediaOptionsMenuController.MenuContents.rawAttachmentValueRepresentation(AVLegibleMediaOptionsMenuController.MenuContents)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVLegibleMediaOptionsMenuController.MenuContents) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVLegibleMediaOptionsMenuController.MenuContents) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("AVKit.AVLegibleMediaOptionsMenuController.StateChangeReason.rawAttachmentValueRepresentation(AVLegibleMediaOptionsMenuController.StateChangeReason)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVLegibleMediaOptionsMenuController.StateChangeReason) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVLegibleMediaOptionsMenuController.StateChangeReason) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("AVKit.AVVideoFrameAnalysisType.rawAttachmentValueRepresentation(AVVideoFrameAnalysisType)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVVideoFrameAnalysisType) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AVVideoFrameAnalysisType) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
