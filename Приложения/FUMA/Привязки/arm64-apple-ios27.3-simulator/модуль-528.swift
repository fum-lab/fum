// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Photos
import PhotosUI

extension КаталогAPI {
    mutating func модуль528() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PhotosUI.PHLivePhotoView.livePhoto(PHLivePhotoView)", "Photos.PHLivePhoto?", "{ $0.livePhoto } as @MainActor @Sendable (PHLivePhotoView) -> Photos.PHLivePhoto?", { $0.livePhoto } as @MainActor @Sendable (PHLivePhotoView) -> Photos.PHLivePhoto?, зависимости: ["Photos"], главныйАктор: true)
        добавитьИзменение("PhotosUI.PHLivePhotoView.livePhoto(PHLivePhotoView,Photos.PHLivePhoto?) set", "Void", "{ $0.livePhoto = $1 } as @MainActor @Sendable (inout PHLivePhotoView, Photos.PHLivePhoto?) -> Void", { $0.livePhoto = $1 } as @MainActor @Sendable (inout PHLivePhotoView, Photos.PHLivePhoto?) -> Void, зависимости: ["Photos"], главныйАктор: true)
        добавить("PhotosUI.PHPickerConfiguration.init(photoLibrary:Photos.PHPhotoLibrary)", "PHPickerConfiguration", "{ PHPickerConfiguration(photoLibrary: $0) } as @Sendable (Photos.PHPhotoLibrary) -> PHPickerConfiguration", { PHPickerConfiguration(photoLibrary: $0) } as @Sendable (Photos.PHPhotoLibrary) -> PHPickerConfiguration, зависимости: ["Photos"])
        добавить("PhotosUI.PHSharedAlbumCreationConfiguration.init(photoLibrary:Photos.PHPhotoLibrary)", "PHSharedAlbumCreationConfiguration", "{ PHSharedAlbumCreationConfiguration(photoLibrary: $0) } as @MainActor @Sendable (Photos.PHPhotoLibrary) -> PHSharedAlbumCreationConfiguration", { PHSharedAlbumCreationConfiguration(photoLibrary: $0) } as @MainActor @Sendable (Photos.PHPhotoLibrary) -> PHSharedAlbumCreationConfiguration, зависимости: ["Photos"], главныйАктор: true)
        добавить("PhotosUI.PHSharedAlbumCreationConfiguration.photoLibrary(PHSharedAlbumCreationConfiguration)", "Photos.PHPhotoLibrary", "{ $0.photoLibrary } as @MainActor @Sendable (PHSharedAlbumCreationConfiguration) -> Photos.PHPhotoLibrary", { $0.photoLibrary } as @MainActor @Sendable (PHSharedAlbumCreationConfiguration) -> Photos.PHPhotoLibrary, зависимости: ["Photos"], главныйАктор: true)
        добавить("PhotosUI.PHSharedAlbumCustomizationViewController.init(albumIdentifier:String,photoLibrary:Photos.PHPhotoLibrary)", "PHSharedAlbumCustomizationViewController", "{ PHSharedAlbumCustomizationViewController(albumIdentifier: $0, photoLibrary: $1) } as @MainActor @Sendable (String, Photos.PHPhotoLibrary) -> PHSharedAlbumCustomizationViewController", { PHSharedAlbumCustomizationViewController(albumIdentifier: $0, photoLibrary: $1) } as @MainActor @Sendable (String, Photos.PHPhotoLibrary) -> PHSharedAlbumCustomizationViewController, зависимости: ["Photos"], главныйАктор: true)
        добавить("PhotosUI.PHSharedAlbumPostingViewController.init(items:[PHPickerResult],defaultAlbumIdentifier:String?,photoLibrary:Photos.PHPhotoLibrary)", "PHSharedAlbumPostingViewController", "{ PHSharedAlbumPostingViewController(items: $0, defaultAlbumIdentifier: $1, photoLibrary: $2) } as @MainActor @Sendable ([PHPickerResult], String?, Photos.PHPhotoLibrary) -> PHSharedAlbumPostingViewController", { PHSharedAlbumPostingViewController(items: $0, defaultAlbumIdentifier: $1, photoLibrary: $2) } as @MainActor @Sendable ([PHPickerResult], String?, Photos.PHPhotoLibrary) -> PHSharedAlbumPostingViewController, зависимости: ["Photos"], главныйАктор: true)
    }
}
