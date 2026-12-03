// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Photos
import PhotosUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б054e5d4c510fd8b3e1e593fb_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PhotosUI.PHProjectAssetElement.cloudAssetIdentifier(PHProjectAssetElement)", "Photos.PHCloudIdentifier", "{ $0.cloudAssetIdentifier } as @Sendable (PHProjectAssetElement) -> Photos.PHCloudIdentifier", { $0.cloudAssetIdentifier } as @Sendable (PHProjectAssetElement) -> Photos.PHCloudIdentifier, зависимости: ["Photos"])
        добавить("PhotosUI.PHProjectExtensionContext.photoLibrary(PHProjectExtensionContext)", "Photos.PHPhotoLibrary", "{ $0.photoLibrary } as @MainActor @Sendable (PHProjectExtensionContext) -> Photos.PHPhotoLibrary", { $0.photoLibrary } as @MainActor @Sendable (PHProjectExtensionContext) -> Photos.PHPhotoLibrary, зависимости: ["Photos"], главныйАктор: true)
        добавить("PhotosUI.PHProjectExtensionContext.project(PHProjectExtensionContext)", "Photos.PHProject", "{ $0.project } as @MainActor @Sendable (PHProjectExtensionContext) -> Photos.PHProject", { $0.project } as @MainActor @Sendable (PHProjectExtensionContext) -> Photos.PHProject, зависимости: ["Photos"], главныйАктор: true)
        добавить("PhotosUI.PHProjectExtensionContext.showEditor(PHProjectExtensionContext,Photos.PHAsset)", "Void", "{ $0.showEditor(for: $1) } as @MainActor @Sendable (PHProjectExtensionContext, Photos.PHAsset) -> Void", { $0.showEditor(for: $1) } as @MainActor @Sendable (PHProjectExtensionContext, Photos.PHAsset) -> Void, зависимости: ["Photos"], главныйАктор: true)
        добавить("PhotosUI.PHProjectSectionContent.cloudAssetIdentifiers(PHProjectSectionContent)", "[Photos.PHCloudIdentifier]", "{ $0.cloudAssetIdentifiers } as @Sendable (PHProjectSectionContent) -> [Photos.PHCloudIdentifier]", { $0.cloudAssetIdentifiers } as @Sendable (PHProjectSectionContent) -> [Photos.PHCloudIdentifier], зависимости: ["Photos"])
    }
}
#endif
