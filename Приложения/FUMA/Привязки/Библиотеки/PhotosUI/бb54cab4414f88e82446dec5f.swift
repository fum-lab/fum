// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Photos
import PhotosUI

extension КаталогAPI {
    mutating func бb54cab4414f88e82446dec5f() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PhotosUI.PHLivePhotoView.livePhoto(PHLivePhotoView)", "Photos.PHLivePhoto?", "{ $0.livePhoto } as @MainActor @Sendable (PHLivePhotoView) -> Photos.PHLivePhoto?", { $0.livePhoto } as @MainActor @Sendable (PHLivePhotoView) -> Photos.PHLivePhoto?, зависимости: ["Photos"], главныйАктор: true)
        добавитьИзменение("PhotosUI.PHLivePhotoView.livePhoto(PHLivePhotoView,Photos.PHLivePhoto?) set", "Void", "{ $0.livePhoto = $1 } as @MainActor @Sendable (inout PHLivePhotoView, Photos.PHLivePhoto?) -> Void", { $0.livePhoto = $1 } as @MainActor @Sendable (inout PHLivePhotoView, Photos.PHLivePhoto?) -> Void, зависимости: ["Photos"], главныйАктор: true)
    }
}
