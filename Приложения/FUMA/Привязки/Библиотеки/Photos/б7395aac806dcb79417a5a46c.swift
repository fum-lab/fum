// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreImage
import Foundation
import Photos

extension КаталогAPI {
    mutating func б7395aac806dcb79417a5a46c() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Photos.PHLivePhotoEditingContext.fullSizeImage(PHLivePhotoEditingContext)", "CoreImage.CIImage", "{ $0.fullSizeImage } as @MainActor @Sendable (PHLivePhotoEditingContext) -> CoreImage.CIImage", { $0.fullSizeImage } as @MainActor @Sendable (PHLivePhotoEditingContext) -> CoreImage.CIImage, зависимости: ["CoreImage"], главныйАктор: true)
    }
}
