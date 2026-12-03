// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import CreateML
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б649020a214a6fbd754f460a1_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateML.MLActionClassifier.VideoAugmentationOptions.rawAttachmentValueRepresentation(MLActionClassifier.VideoAugmentationOptions)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MLActionClassifier.VideoAugmentationOptions) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MLActionClassifier.VideoAugmentationOptions) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
