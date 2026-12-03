// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import VisionKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1ccedc7e1d83388016ecf0a8_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("VisionKit.ImageAnalyzer.AnalysisTypes.rawAttachmentValueRepresentation(ImageAnalyzer.AnalysisTypes)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ImageAnalyzer.AnalysisTypes) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (ImageAnalyzer.AnalysisTypes) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
