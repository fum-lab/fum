// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreImage
import Foundation
import Photos

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б7395aac806dcb79417a5a46c_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Photos.PHLivePhotoEditingContext.fullSizeImage(PHLivePhotoEditingContext)", "CoreImage.CIImage", "{ $0.fullSizeImage } as @MainActor @Sendable (PHLivePhotoEditingContext) -> CoreImage.CIImage", { $0.fullSizeImage } as @MainActor @Sendable (PHLivePhotoEditingContext) -> CoreImage.CIImage, зависимости: ["CoreImage"], главныйАктор: true)
    }
}
#endif
