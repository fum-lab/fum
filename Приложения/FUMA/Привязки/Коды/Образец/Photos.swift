// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Photos

@MainActor func примерPhotos(_ числа: inout [String: String]) {
    числа["Photos.PHAccessLevel.init(rawValue:Int)"] = String(PHAccessLevel.addOnly.rawValue as Int)
    числа["Photos.PHAsset.AdjustmentsState.init(rawValue:Int)"] = String(PHAsset.AdjustmentsState.cameraAutoAdjusted.rawValue as Int)
    числа["Photos.PHAsset.OriginalResourceChoice.init(rawValue:Int)"] = String(PHAsset.OriginalResourceChoice.compressed.rawValue as Int)
    числа["Photos.PHAsset.PlaybackStyle.init(rawValue:Int)"] = String(PHAsset.PlaybackStyle.image.rawValue as Int)
    числа["Photos.PHAsset.PlaybackVariation.init(rawValue:Int)"] = String(PHAsset.PlaybackVariation.autoloop.rawValue as Int)
    числа["Photos.PHAsset.Rating.init(rawValue:Int)"] = String(PHAsset.Rating.five.rawValue as Int)
    числа["Photos.PHAssetBurstSelectionType.init(rawValue:UInt)"] = String(PHAssetBurstSelectionType.autoPick.rawValue as UInt)
    числа["Photos.PHAssetCollectionSubtype.init(rawValue:Int)"] = String(PHAssetCollectionSubtype.albumCloudShared.rawValue as Int)
    числа["Photos.PHAssetCollectionType.init(rawValue:Int)"] = String(PHAssetCollectionType.album.rawValue as Int)
    числа["Photos.PHAssetEditOperation.init(rawValue:Int)"] = String(PHAssetEditOperation.content.rawValue as Int)
    числа["Photos.PHAssetMediaSubtype.init(rawValue:UInt)"] = String(PHAssetMediaSubtype.photoAnimation.rawValue as UInt)
    числа["Photos.PHAssetMediaType.init(rawValue:Int)"] = String(PHAssetMediaType.audio.rawValue as Int)
    числа["Photos.PHAssetResourceType.init(rawValue:Int)"] = String(PHAssetResourceType.adjustmentBasePairedVideo.rawValue as Int)
    числа["Photos.PHAssetResourceUploadJob.Action.init(rawValue:Int)"] = String(PHAssetResourceUploadJob.Action.acknowledge.rawValue as Int)
    числа["Photos.PHAssetResourceUploadJob.State.init(rawValue:Int)"] = String(PHAssetResourceUploadJob.State.cancelled.rawValue as Int)
    числа["Photos.PHAssetSourceType.init(rawValue:UInt)"] = String(PHAssetSourceType.typeCloudShared.rawValue as UInt)
    числа["Photos.PHAuthorizationStatus.init(rawValue:Int)"] = String(PHAuthorizationStatus.authorized.rawValue as Int)
    числа["Photos.PHBackgroundResourceUploadProcessingResult.init(rawValue:Int)"] = String(PHBackgroundResourceUploadProcessingResult.completed.rawValue as Int)
    числа["Photos.PHCollectionEditOperation.init(rawValue:Int)"] = String(PHCollectionEditOperation.addContent.rawValue as Int)
    числа["Photos.PHCollectionListSubtype.init(rawValue:Int)"] = String(PHCollectionListSubtype.any.rawValue as Int)
    числа["Photos.PHCollectionListType.init(rawValue:Int)"] = String(PHCollectionListType.folder.rawValue as Int)
    числа["Photos.PHImageContentMode.init(rawValue:Int)"] = String(PHImageContentMode.aspectFill.rawValue as Int)
    числа["Photos.PHImageRequestOptionsDeliveryMode.init(rawValue:Int)"] = String(PHImageRequestOptionsDeliveryMode.fastFormat.rawValue as Int)
    числа["Photos.PHImageRequestOptionsResizeMode.init(rawValue:Int)"] = String(PHImageRequestOptionsResizeMode.exact.rawValue as Int)
    числа["Photos.PHImageRequestOptionsVersion.init(rawValue:Int)"] = String(PHImageRequestOptionsVersion.current.rawValue as Int)
    числа["Photos.PHLivePhotoEditingErrorCode.init(rawValue:Int)"] = подобрать { (n: Int) -> Int? in PHLivePhotoEditingErrorCode(rawValue: n)?.rawValue }
    числа["Photos.PHLivePhotoFrameType.init(rawValue:Int)"] = String(PHLivePhotoFrameType.photo.rawValue as Int)
    числа["Photos.PHObjectType.init(rawValue:Int)"] = String(PHObjectType.asset.rawValue as Int)
    числа["Photos.PHPhotosError.Code.init(rawValue:Int)"] = String(PHPhotosError.Code.accessRestricted.rawValue as Int)
    числа["Photos.PHVideoRequestOptionsDeliveryMode.init(rawValue:Int)"] = String(PHVideoRequestOptionsDeliveryMode.automatic.rawValue as Int)
    числа["Photos.PHVideoRequestOptionsVersion.init(rawValue:Int)"] = String(PHVideoRequestOptionsVersion.current.rawValue as Int)
}
