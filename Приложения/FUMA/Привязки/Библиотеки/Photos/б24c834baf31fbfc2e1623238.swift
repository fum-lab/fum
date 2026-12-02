// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import Photos

extension КаталогAPI {
    mutating func б24c834baf31fbfc2e1623238() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Photos.PHAssetResourceUploadJob.Action.rawAttachmentValueRepresentation(PHAssetResourceUploadJob.Action)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PHAssetResourceUploadJob.Action) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PHAssetResourceUploadJob.Action) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("Photos.PHAssetResourceUploadJob.State.rawAttachmentValueRepresentation(PHAssetResourceUploadJob.State)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PHAssetResourceUploadJob.State) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PHAssetResourceUploadJob.State) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("Photos.PHBackgroundResourceUploadProcessingResult.rawAttachmentValueRepresentation(PHBackgroundResourceUploadProcessingResult)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PHBackgroundResourceUploadProcessingResult) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PHBackgroundResourceUploadProcessingResult) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
