// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import Photos

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыPhotos() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("Photos.PHAccessLevel.rawValue(PHAccessLevel)", "Int", "{ $0.rawValue } as @Sendable (PHAccessLevel) -> Int", { $0.rawValue } as @Sendable (PHAccessLevel) -> Int)
        добавить("Photos.PHAsset.AdjustmentsState.rawValue(PHAsset.AdjustmentsState)", "Int", "{ $0.rawValue } as @Sendable (PHAsset.AdjustmentsState) -> Int", { $0.rawValue } as @Sendable (PHAsset.AdjustmentsState) -> Int)
        добавить("Photos.PHAsset.OriginalResourceChoice.rawValue(PHAsset.OriginalResourceChoice)", "Int", "{ $0.rawValue } as @Sendable (PHAsset.OriginalResourceChoice) -> Int", { $0.rawValue } as @Sendable (PHAsset.OriginalResourceChoice) -> Int)
        добавить("Photos.PHAsset.PlaybackStyle.rawValue(PHAsset.PlaybackStyle)", "Int", "{ $0.rawValue } as @Sendable (PHAsset.PlaybackStyle) -> Int", { $0.rawValue } as @Sendable (PHAsset.PlaybackStyle) -> Int)
        добавить("Photos.PHAsset.PlaybackVariation.rawValue(PHAsset.PlaybackVariation)", "Int", "{ $0.rawValue } as @Sendable (PHAsset.PlaybackVariation) -> Int", { $0.rawValue } as @Sendable (PHAsset.PlaybackVariation) -> Int)
        добавить("Photos.PHAsset.Rating.rawValue(PHAsset.Rating)", "Int", "{ $0.rawValue } as @Sendable (PHAsset.Rating) -> Int", { $0.rawValue } as @Sendable (PHAsset.Rating) -> Int)
        добавить("Photos.PHAssetBurstSelectionType.rawValue(PHAssetBurstSelectionType)", "UInt", "{ $0.rawValue } as @Sendable (PHAssetBurstSelectionType) -> UInt", { $0.rawValue } as @Sendable (PHAssetBurstSelectionType) -> UInt)
        добавить("Photos.PHAssetCollectionSubtype.rawValue(PHAssetCollectionSubtype)", "Int", "{ $0.rawValue } as @Sendable (PHAssetCollectionSubtype) -> Int", { $0.rawValue } as @Sendable (PHAssetCollectionSubtype) -> Int)
        добавить("Photos.PHAssetCollectionType.rawValue(PHAssetCollectionType)", "Int", "{ $0.rawValue } as @Sendable (PHAssetCollectionType) -> Int", { $0.rawValue } as @Sendable (PHAssetCollectionType) -> Int)
        добавить("Photos.PHAssetEditOperation.rawValue(PHAssetEditOperation)", "Int", "{ $0.rawValue } as @Sendable (PHAssetEditOperation) -> Int", { $0.rawValue } as @Sendable (PHAssetEditOperation) -> Int)
        добавить("Photos.PHAssetMediaSubtype.rawValue(PHAssetMediaSubtype)", "UInt", "{ $0.rawValue } as @Sendable (PHAssetMediaSubtype) -> UInt", { $0.rawValue } as @Sendable (PHAssetMediaSubtype) -> UInt)
        добавить("Photos.PHAssetMediaType.rawValue(PHAssetMediaType)", "Int", "{ $0.rawValue } as @Sendable (PHAssetMediaType) -> Int", { $0.rawValue } as @Sendable (PHAssetMediaType) -> Int)
        добавить("Photos.PHAssetResourceType.rawValue(PHAssetResourceType)", "Int", "{ $0.rawValue } as @Sendable (PHAssetResourceType) -> Int", { $0.rawValue } as @Sendable (PHAssetResourceType) -> Int)
        добавить("Photos.PHAssetResourceUploadJob.Action.rawValue(PHAssetResourceUploadJob.Action)", "Int", "{ $0.rawValue } as @Sendable (PHAssetResourceUploadJob.Action) -> Int", { $0.rawValue } as @Sendable (PHAssetResourceUploadJob.Action) -> Int)
        добавить("Photos.PHAssetResourceUploadJob.State.rawValue(PHAssetResourceUploadJob.State)", "Int", "{ $0.rawValue } as @Sendable (PHAssetResourceUploadJob.State) -> Int", { $0.rawValue } as @Sendable (PHAssetResourceUploadJob.State) -> Int)
        добавить("Photos.PHAssetSourceType.rawValue(PHAssetSourceType)", "UInt", "{ $0.rawValue } as @Sendable (PHAssetSourceType) -> UInt", { $0.rawValue } as @Sendable (PHAssetSourceType) -> UInt)
        добавить("Photos.PHAuthorizationStatus.rawValue(PHAuthorizationStatus)", "Int", "{ $0.rawValue } as @Sendable (PHAuthorizationStatus) -> Int", { $0.rawValue } as @Sendable (PHAuthorizationStatus) -> Int)
        добавить("Photos.PHCollectionEditOperation.rawValue(PHCollectionEditOperation)", "Int", "{ $0.rawValue } as @Sendable (PHCollectionEditOperation) -> Int", { $0.rawValue } as @Sendable (PHCollectionEditOperation) -> Int)
        добавить("Photos.PHCollectionListSubtype.rawValue(PHCollectionListSubtype)", "Int", "{ $0.rawValue } as @Sendable (PHCollectionListSubtype) -> Int", { $0.rawValue } as @Sendable (PHCollectionListSubtype) -> Int)
        добавить("Photos.PHCollectionListType.rawValue(PHCollectionListType)", "Int", "{ $0.rawValue } as @Sendable (PHCollectionListType) -> Int", { $0.rawValue } as @Sendable (PHCollectionListType) -> Int)
        добавить("Photos.PHImageContentMode.rawValue(PHImageContentMode)", "Int", "{ $0.rawValue } as @Sendable (PHImageContentMode) -> Int", { $0.rawValue } as @Sendable (PHImageContentMode) -> Int)
        добавить("Photos.PHImageRequestOptionsDeliveryMode.rawValue(PHImageRequestOptionsDeliveryMode)", "Int", "{ $0.rawValue } as @Sendable (PHImageRequestOptionsDeliveryMode) -> Int", { $0.rawValue } as @Sendable (PHImageRequestOptionsDeliveryMode) -> Int)
        добавить("Photos.PHImageRequestOptionsResizeMode.rawValue(PHImageRequestOptionsResizeMode)", "Int", "{ $0.rawValue } as @Sendable (PHImageRequestOptionsResizeMode) -> Int", { $0.rawValue } as @Sendable (PHImageRequestOptionsResizeMode) -> Int)
        добавить("Photos.PHImageRequestOptionsVersion.rawValue(PHImageRequestOptionsVersion)", "Int", "{ $0.rawValue } as @Sendable (PHImageRequestOptionsVersion) -> Int", { $0.rawValue } as @Sendable (PHImageRequestOptionsVersion) -> Int)
        добавить("Photos.PHLivePhotoEditingErrorCode.rawValue(PHLivePhotoEditingErrorCode)", "Int", "{ $0.rawValue } as @Sendable (PHLivePhotoEditingErrorCode) -> Int", { $0.rawValue } as @Sendable (PHLivePhotoEditingErrorCode) -> Int)
        добавить("Photos.PHLivePhotoEditingOption.rawValue(PHLivePhotoEditingOption)", "String", "{ $0.rawValue } as @Sendable (PHLivePhotoEditingOption) -> String", { $0.rawValue } as @Sendable (PHLivePhotoEditingOption) -> String)
        добавить("Photos.PHLivePhotoFrameType.rawValue(PHLivePhotoFrameType)", "Int", "{ $0.rawValue } as @Sendable (PHLivePhotoFrameType) -> Int", { $0.rawValue } as @Sendable (PHLivePhotoFrameType) -> Int)
        добавить("Photos.PHObjectType.rawValue(PHObjectType)", "Int", "{ $0.rawValue } as @Sendable (PHObjectType) -> Int", { $0.rawValue } as @Sendable (PHObjectType) -> Int)
        добавить("Photos.PHPhotosError.Code.rawValue(PHPhotosError.Code)", "Int", "{ $0.rawValue } as @Sendable (PHPhotosError.Code) -> Int", { $0.rawValue } as @Sendable (PHPhotosError.Code) -> Int)
        добавить("Photos.PHVideoRequestOptionsDeliveryMode.rawValue(PHVideoRequestOptionsDeliveryMode)", "Int", "{ $0.rawValue } as @Sendable (PHVideoRequestOptionsDeliveryMode) -> Int", { $0.rawValue } as @Sendable (PHVideoRequestOptionsDeliveryMode) -> Int)
        добавить("Photos.PHVideoRequestOptionsVersion.rawValue(PHVideoRequestOptionsVersion)", "Int", "{ $0.rawValue } as @Sendable (PHVideoRequestOptionsVersion) -> Int", { $0.rawValue } as @Sendable (PHVideoRequestOptionsVersion) -> Int)
    }
}
#endif
