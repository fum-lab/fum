// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import Photos

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б462a269ae34b266b7c84f7ae_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Photos.PHLivePhotoEditingErrorCode.rawAttachmentValueRepresentation(PHLivePhotoEditingErrorCode)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PHLivePhotoEditingErrorCode) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PHLivePhotoEditingErrorCode) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
