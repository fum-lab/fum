// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import PhotosUI

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыPhotosUI() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("PhotosUI.PHLivePhotoViewContentMode.rawValue(PHLivePhotoViewContentMode)", "Int", "{ $0.rawValue } as @Sendable (PHLivePhotoViewContentMode) -> Int", { $0.rawValue } as @Sendable (PHLivePhotoViewContentMode) -> Int)
        добавить("PhotosUI.PHLivePhotoViewPlaybackStyle.rawValue(PHLivePhotoViewPlaybackStyle)", "Int", "{ $0.rawValue } as @Sendable (PHLivePhotoViewPlaybackStyle) -> Int", { $0.rawValue } as @Sendable (PHLivePhotoViewPlaybackStyle) -> Int)
        добавить("PhotosUI.PHPhotosUIError.Code.rawValue(PHPhotosUIError.Code)", "Int", "{ $0.rawValue } as @Sendable (PHPhotosUIError.Code) -> Int", { $0.rawValue } as @Sendable (PHPhotosUIError.Code) -> Int)
        добавить("PhotosUI.PHPickerCapabilities.rawValue(PHPickerCapabilities)", "UInt", "{ $0.rawValue } as @Sendable (PHPickerCapabilities) -> UInt", { $0.rawValue } as @Sendable (PHPickerCapabilities) -> UInt)
        добавить("PhotosUI.PHPickerConfigurationAssetRepresentationMode.rawValue(PHPickerConfigurationAssetRepresentationMode)", "Int", "{ $0.rawValue } as @Sendable (PHPickerConfigurationAssetRepresentationMode) -> Int", { $0.rawValue } as @Sendable (PHPickerConfigurationAssetRepresentationMode) -> Int)
        добавить("PhotosUI.PHPickerConfigurationSelection.rawValue(PHPickerConfigurationSelection)", "Int", "{ $0.rawValue } as @Sendable (PHPickerConfigurationSelection) -> Int", { $0.rawValue } as @Sendable (PHPickerConfigurationSelection) -> Int)
        добавить("PhotosUI.PHPickerMetadataOptions.rawValue(PHPickerMetadataOptions)", "UInt", "{ $0.rawValue } as @Sendable (PHPickerMetadataOptions) -> UInt", { $0.rawValue } as @Sendable (PHPickerMetadataOptions) -> UInt)
        добавить("PhotosUI.PHPickerPrimaryButtonType.rawValue(PHPickerPrimaryButtonType)", "Int", "{ $0.rawValue } as @Sendable (PHPickerPrimaryButtonType) -> Int", { $0.rawValue } as @Sendable (PHPickerPrimaryButtonType) -> Int)
        добавить("PhotosUI.PHPickerResultThumbnailSize.rawValue(PHPickerResultThumbnailSize)", "Int", "{ $0.rawValue } as @Sendable (PHPickerResultThumbnailSize) -> Int", { $0.rawValue } as @Sendable (PHPickerResultThumbnailSize) -> Int)
        добавить("PhotosUI.PHPickerSecondaryButtonType.rawValue(PHPickerSecondaryButtonType)", "Int", "{ $0.rawValue } as @Sendable (PHPickerSecondaryButtonType) -> Int", { $0.rawValue } as @Sendable (PHPickerSecondaryButtonType) -> Int)
        добавить("PhotosUI.PHProjectCategory.rawValue(PHProjectCategory)", "String", "{ $0.rawValue } as @Sendable (PHProjectCategory) -> String", { $0.rawValue } as @Sendable (PHProjectCategory) -> String)
        добавить("PhotosUI.PHProjectInfo.CreationSource.rawValue(PHProjectInfo.CreationSource)", "Int", "{ $0.rawValue } as @Sendable (PHProjectInfo.CreationSource) -> Int", { $0.rawValue } as @Sendable (PHProjectInfo.CreationSource) -> Int)
        добавить("PhotosUI.PHProjectRegionOfInterest.Identifier.rawValue(PHProjectRegionOfInterest.Identifier)", "String", "{ $0.rawValue } as @Sendable (PHProjectRegionOfInterest.Identifier) -> String", { $0.rawValue } as @Sendable (PHProjectRegionOfInterest.Identifier) -> String)
        добавить("PhotosUI.PHProjectSection.SectionType.rawValue(PHProjectSection.SectionType)", "Int", "{ $0.rawValue } as @Sendable (PHProjectSection.SectionType) -> Int", { $0.rawValue } as @Sendable (PHProjectSection.SectionType) -> Int)
        добавить("PhotosUI.PHProjectTextElement.ElementType.rawValue(PHProjectTextElement.ElementType)", "Int", "{ $0.rawValue } as @Sendable (PHProjectTextElement.ElementType) -> Int", { $0.rawValue } as @Sendable (PHProjectTextElement.ElementType) -> Int)
        добавить("PhotosUI.PHProjectType.rawValue(PHProjectType)", "String", "{ $0.rawValue } as @Sendable (PHProjectType) -> String", { $0.rawValue } as @Sendable (PHProjectType) -> String)
        добавить("PhotosUI.PHSharedAlbumCreationSharingPolicy.rawValue(PHSharedAlbumCreationSharingPolicy)", "Int", "{ $0.rawValue } as @Sendable (PHSharedAlbumCreationSharingPolicy) -> Int", { $0.rawValue } as @Sendable (PHSharedAlbumCreationSharingPolicy) -> Int)
    }
}
#endif
