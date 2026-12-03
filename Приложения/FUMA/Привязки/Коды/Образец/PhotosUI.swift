// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import PhotosUI

@MainActor func примерPhotosUI(_ числа: inout [String: String]) {
    числа["PhotosUI.PHLivePhotoViewContentMode.init(rawValue:Int)"] = String(PHLivePhotoViewContentMode.aspectFill.rawValue as Int)
    числа["PhotosUI.PHLivePhotoViewPlaybackStyle.init(rawValue:Int)"] = String(PHLivePhotoViewPlaybackStyle.full.rawValue as Int)
    числа["PhotosUI.PHPhotosUIError.Code.init(rawValue:Int)"] = String(PHPhotosUIError.Code.assetCollectionCreationFailed.rawValue as Int)
    числа["PhotosUI.PHPickerCapabilities.init(rawValue:UInt)"] = String(PHPickerCapabilities.automaticModalInPresentation.rawValue as UInt)
    числа["PhotosUI.PHPickerConfigurationAssetRepresentationMode.init(rawValue:Int)"] = String(PHPickerConfigurationAssetRepresentationMode.automatic.rawValue as Int)
    числа["PhotosUI.PHPickerConfigurationSelection.init(rawValue:Int)"] = String(PHPickerConfigurationSelection.continuous.rawValue as Int)
    числа["PhotosUI.PHPickerMetadataOptions.init(rawValue:UInt)"] = String(PHPickerMetadataOptions.removeAppleReferenceImage.rawValue as UInt)
    числа["PhotosUI.PHPickerPrimaryButtonType.init(rawValue:Int)"] = String(PHPickerPrimaryButtonType.add.rawValue as Int)
    числа["PhotosUI.PHPickerResultThumbnailSize.init(rawValue:Int)"] = String(PHPickerResultThumbnailSize.small.rawValue as Int)
    числа["PhotosUI.PHPickerSecondaryButtonType.init(rawValue:Int)"] = String(PHPickerSecondaryButtonType.automatic.rawValue as Int)
    числа["PhotosUI.PHProjectInfo.CreationSource.init(rawValue:Int)"] = String(PHProjectInfo.CreationSource.album.rawValue as Int)
    числа["PhotosUI.PHProjectSection.SectionType.init(rawValue:Int)"] = String(PHProjectSection.SectionType.auxiliary.rawValue as Int)
    числа["PhotosUI.PHProjectTextElement.ElementType.init(rawValue:Int)"] = String(PHProjectTextElement.ElementType.body.rawValue as Int)
    числа["PhotosUI.PHSharedAlbumCreationSharingPolicy.init(rawValue:Int)"] = подобрать { (n: Int) -> Int? in PHSharedAlbumCreationSharingPolicy(rawValue: n)?.rawValue }
}
