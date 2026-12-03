// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import PhotosUI

@MainActor func примерPhotosUI(_ значения: inout [String: String]) {
    значения["PhotosUI.PHLivePhotoViewContentMode.init(rawValue:Int)"] = String(PHLivePhotoViewContentMode.aspectFill.rawValue as Int)
    значения["PhotosUI.PHLivePhotoViewPlaybackStyle.init(rawValue:Int)"] = String(PHLivePhotoViewPlaybackStyle.full.rawValue as Int)
    значения["PhotosUI.PHPhotosUIError.Code.init(rawValue:Int)"] = String(PHPhotosUIError.Code.assetCollectionCreationFailed.rawValue as Int)
    значения["PhotosUI.PHPickerCapabilities.init(rawValue:UInt)"] = String(PHPickerCapabilities.automaticModalInPresentation.rawValue as UInt)
    значения["PhotosUI.PHPickerConfigurationAssetRepresentationMode.init(rawValue:Int)"] = String(PHPickerConfigurationAssetRepresentationMode.automatic.rawValue as Int)
    значения["PhotosUI.PHPickerConfigurationSelection.init(rawValue:Int)"] = String(PHPickerConfigurationSelection.continuous.rawValue as Int)
    значения["PhotosUI.PHPickerMetadataOptions.init(rawValue:UInt)"] = String(PHPickerMetadataOptions.removeAppleReferenceImage.rawValue as UInt)
    значения["PhotosUI.PHPickerPrimaryButtonType.init(rawValue:Int)"] = String(PHPickerPrimaryButtonType.add.rawValue as Int)
    значения["PhotosUI.PHPickerResultThumbnailSize.init(rawValue:Int)"] = String(PHPickerResultThumbnailSize.small.rawValue as Int)
    значения["PhotosUI.PHPickerSecondaryButtonType.init(rawValue:Int)"] = String(PHPickerSecondaryButtonType.automatic.rawValue as Int)
    значения["PhotosUI.PHProjectCategory.init(rawValue:String)"] = String(PHProjectCategory.book.rawValue as String)
    значения["PhotosUI.PHProjectInfo.CreationSource.init(rawValue:Int)"] = String(PHProjectInfo.CreationSource.album.rawValue as Int)
    значения["PhotosUI.PHProjectRegionOfInterest.Identifier.init(rawValue:String)"] = подобрать { (n: String) -> String? in PHProjectRegionOfInterest.Identifier(rawValue: n).rawValue }
    значения["PhotosUI.PHProjectSection.SectionType.init(rawValue:Int)"] = String(PHProjectSection.SectionType.auxiliary.rawValue as Int)
    значения["PhotosUI.PHProjectTextElement.ElementType.init(rawValue:Int)"] = String(PHProjectTextElement.ElementType.body.rawValue as Int)
    значения["PhotosUI.PHProjectType.init(rawValue:String)"] = String(PHProjectType.undefined.rawValue as String)
    значения["PhotosUI.PHSharedAlbumCreationSharingPolicy.init(rawValue:Int)"] = подобрать { (n: Int) -> Int? in PHSharedAlbumCreationSharingPolicy(rawValue: n)?.rawValue }
}
