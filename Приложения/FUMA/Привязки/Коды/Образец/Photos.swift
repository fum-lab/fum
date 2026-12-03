// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Photos

@MainActor func примерPhotos(_ значения: inout [String: String]) {
    значения["Photos.PHAccessLevel.init(rawValue:Int)"] = String(PHAccessLevel.addOnly.rawValue as Int)
    значения["Photos.PHAsset.AdjustmentsState.init(rawValue:Int)"] = String(PHAsset.AdjustmentsState.cameraAutoAdjusted.rawValue as Int)
    значения["Photos.PHAsset.OriginalResourceChoice.init(rawValue:Int)"] = String(PHAsset.OriginalResourceChoice.compressed.rawValue as Int)
    значения["Photos.PHAsset.PlaybackStyle.init(rawValue:Int)"] = String(PHAsset.PlaybackStyle.image.rawValue as Int)
    значения["Photos.PHAsset.PlaybackVariation.init(rawValue:Int)"] = String(PHAsset.PlaybackVariation.autoloop.rawValue as Int)
    значения["Photos.PHAsset.Rating.init(rawValue:Int)"] = String(PHAsset.Rating.five.rawValue as Int)
    значения["Photos.PHAssetBurstSelectionType.init(rawValue:UInt)"] = String(PHAssetBurstSelectionType.autoPick.rawValue as UInt)
    значения["Photos.PHAssetCollectionSubtype.init(rawValue:Int)"] = String(PHAssetCollectionSubtype.albumCloudShared.rawValue as Int)
    значения["Photos.PHAssetCollectionType.init(rawValue:Int)"] = String(PHAssetCollectionType.album.rawValue as Int)
    значения["Photos.PHAssetEditOperation.init(rawValue:Int)"] = String(PHAssetEditOperation.content.rawValue as Int)
    значения["Photos.PHAssetMediaSubtype.init(rawValue:UInt)"] = String(PHAssetMediaSubtype.photoAnimation.rawValue as UInt)
    значения["Photos.PHAssetMediaType.init(rawValue:Int)"] = String(PHAssetMediaType.audio.rawValue as Int)
    значения["Photos.PHAssetResourceType.init(rawValue:Int)"] = String(PHAssetResourceType.adjustmentBasePairedVideo.rawValue as Int)
    значения["Photos.PHAssetResourceUploadJob.Action.init(rawValue:Int)"] = String(PHAssetResourceUploadJob.Action.acknowledge.rawValue as Int)
    значения["Photos.PHAssetResourceUploadJob.State.init(rawValue:Int)"] = String(PHAssetResourceUploadJob.State.cancelled.rawValue as Int)
    значения["Photos.PHAssetSourceType.init(rawValue:UInt)"] = String(PHAssetSourceType.typeCloudShared.rawValue as UInt)
    значения["Photos.PHAuthorizationStatus.init(rawValue:Int)"] = String(PHAuthorizationStatus.authorized.rawValue as Int)
    значения["Photos.PHBackgroundResourceUploadProcessingResult.init(rawValue:Int)"] = String(PHBackgroundResourceUploadProcessingResult.completed.rawValue as Int)
    значения["Photos.PHCollectionEditOperation.init(rawValue:Int)"] = String(PHCollectionEditOperation.addContent.rawValue as Int)
    значения["Photos.PHCollectionListSubtype.init(rawValue:Int)"] = String(PHCollectionListSubtype.any.rawValue as Int)
    значения["Photos.PHCollectionListType.init(rawValue:Int)"] = String(PHCollectionListType.folder.rawValue as Int)
    значения["Photos.PHImageContentMode.init(rawValue:Int)"] = String(PHImageContentMode.aspectFill.rawValue as Int)
    значения["Photos.PHImageRequestOptionsDeliveryMode.init(rawValue:Int)"] = String(PHImageRequestOptionsDeliveryMode.fastFormat.rawValue as Int)
    значения["Photos.PHImageRequestOptionsResizeMode.init(rawValue:Int)"] = String(PHImageRequestOptionsResizeMode.exact.rawValue as Int)
    значения["Photos.PHImageRequestOptionsVersion.init(rawValue:Int)"] = String(PHImageRequestOptionsVersion.current.rawValue as Int)
    значения["Photos.PHLivePhotoEditingErrorCode.init(rawValue:Int)"] = подобрать { (n: Int) -> Int? in PHLivePhotoEditingErrorCode(rawValue: n)?.rawValue }
    значения["Photos.PHLivePhotoEditingOption.init(rawValue:String)"] = String(PHLivePhotoEditingOption.shouldRenderAtPlaybackTime.rawValue as String)
    значения["Photos.PHLivePhotoFrameType.init(rawValue:Int)"] = String(PHLivePhotoFrameType.photo.rawValue as Int)
    значения["Photos.PHObjectType.init(rawValue:Int)"] = String(PHObjectType.asset.rawValue as Int)
    значения["Photos.PHPhotosError.Code.init(rawValue:Int)"] = String(PHPhotosError.Code.accessRestricted.rawValue as Int)
    значения["Photos.PHVideoRequestOptionsDeliveryMode.init(rawValue:Int)"] = String(PHVideoRequestOptionsDeliveryMode.automatic.rawValue as Int)
    значения["Photos.PHVideoRequestOptionsVersion.init(rawValue:Int)"] = String(PHVideoRequestOptionsVersion.current.rawValue as Int)
}
