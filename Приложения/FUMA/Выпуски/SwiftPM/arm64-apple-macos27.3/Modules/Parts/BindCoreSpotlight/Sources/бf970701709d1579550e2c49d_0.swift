// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreSpotlight
import CoreVideo
import Foundation
import FoundationModels

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf970701709d1579550e2c49d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreSpotlight.SearchPipelineDataType.rawAttachmentValueRepresentation(SearchPipelineDataType)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SearchPipelineDataType) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SearchPipelineDataType) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo", "FoundationModels"], главныйАктор: true)
    }
}
#endif
