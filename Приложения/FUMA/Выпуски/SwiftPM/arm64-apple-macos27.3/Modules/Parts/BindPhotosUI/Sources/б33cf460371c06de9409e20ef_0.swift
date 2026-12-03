// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import PhotosUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б33cf460371c06de9409e20ef_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PhotosUI.PHLivePhotoViewPlaybackStyle.rawAttachmentValueRepresentation(PHLivePhotoViewPlaybackStyle)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PHLivePhotoViewPlaybackStyle) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (PHLivePhotoViewPlaybackStyle) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
