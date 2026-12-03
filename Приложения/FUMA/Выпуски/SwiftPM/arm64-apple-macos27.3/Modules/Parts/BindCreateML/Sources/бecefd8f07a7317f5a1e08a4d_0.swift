// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import CreateML
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бecefd8f07a7317f5a1e08a4d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateML.MLHandActionClassifier.VideoAugmentationOptions.rawAttachmentValueRepresentation(MLHandActionClassifier.VideoAugmentationOptions)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MLHandActionClassifier.VideoAugmentationOptions) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MLHandActionClassifier.VideoAugmentationOptions) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("CreateML.MLHandPoseClassifier.ImageAugmentationOptions.rawAttachmentValueRepresentation(MLHandPoseClassifier.ImageAugmentationOptions)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MLHandPoseClassifier.ImageAugmentationOptions) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MLHandPoseClassifier.ImageAugmentationOptions) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("CreateML.MLImageClassifier.ImageAugmentationOptions.rawAttachmentValueRepresentation(MLImageClassifier.ImageAugmentationOptions)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MLImageClassifier.ImageAugmentationOptions) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MLImageClassifier.ImageAugmentationOptions) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("CreateML.MLStyleTransfer.ModelParameters.ModelAlgorithmType.rawAttachmentValueRepresentation(MLStyleTransfer.ModelParameters.ModelAlgorithmType)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MLStyleTransfer.ModelParameters.ModelAlgorithmType) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (MLStyleTransfer.ModelParameters.ModelAlgorithmType) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
