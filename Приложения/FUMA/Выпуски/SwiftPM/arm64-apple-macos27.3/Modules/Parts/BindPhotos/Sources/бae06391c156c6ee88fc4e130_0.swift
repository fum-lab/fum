// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Photos

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бae06391c156c6ee88fc4e130_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Photos.PHAssetResourceManager.default()", "PHAssetResourceManager", "{ PHAssetResourceManager.`default`() } as @Sendable () -> PHAssetResourceManager", { PHAssetResourceManager.`default`() } as @Sendable () -> PHAssetResourceManager)
        добавить("Photos.PHAssetResourceUploadJobChangeRequest.createJob(destination:Foundation.URLRequest,resource:PHAssetResource)", "Void", "{ PHAssetResourceUploadJobChangeRequest.createJob(destination: $0, resource: $1) } as @MainActor @Sendable (Foundation.URLRequest, PHAssetResource) -> Void", { PHAssetResourceUploadJobChangeRequest.createJob(destination: $0, resource: $1) } as @MainActor @Sendable (Foundation.URLRequest, PHAssetResource) -> Void, главныйАктор: true)
        добавить("Photos.PHImageManager.default()", "PHImageManager", "{ PHImageManager.`default`() } as @Sendable () -> PHImageManager", { PHImageManager.`default`() } as @Sendable () -> PHImageManager)
        добавить("Photos.PHLivePhotoEditingErrorCode.!=(PHLivePhotoEditingErrorCode,PHLivePhotoEditingErrorCode)", "Bool", "{ $0 != $1 } as @Sendable (PHLivePhotoEditingErrorCode, PHLivePhotoEditingErrorCode) -> Bool", { $0 != $1 } as @Sendable (PHLivePhotoEditingErrorCode, PHLivePhotoEditingErrorCode) -> Bool)
        добавить("Photos.PHLivePhotoEditingErrorCode.hashValue(PHLivePhotoEditingErrorCode)", "Int", "{ $0.hashValue } as @Sendable (PHLivePhotoEditingErrorCode) -> Int", { $0.hashValue } as @Sendable (PHLivePhotoEditingErrorCode) -> Int)
        добавить("Photos.PHLivePhotoEditingErrorCode.init(rawValue:Int)", "PHLivePhotoEditingErrorCode?", "{ PHLivePhotoEditingErrorCode(rawValue: $0) } as @Sendable (Int) -> PHLivePhotoEditingErrorCode?", { PHLivePhotoEditingErrorCode(rawValue: $0) } as @Sendable (Int) -> PHLivePhotoEditingErrorCode?)
        добавить("Photos.PHProject.hasProjectPreview(PHProject)", "Bool", "{ $0.hasProjectPreview } as @Sendable (PHProject) -> Bool", { $0.hasProjectPreview } as @Sendable (PHProject) -> Bool)
        добавить("Photos.PHProject.projectExtensionData(PHProject)", "Foundation.Data", "{ $0.projectExtensionData } as @Sendable (PHProject) -> Foundation.Data", { $0.projectExtensionData } as @Sendable (PHProject) -> Foundation.Data)
        добавить("Photos.PHProjectChangeRequest.init(project:PHProject)", "PHProjectChangeRequest", "{ PHProjectChangeRequest(project: $0) } as @MainActor @Sendable (PHProject) -> PHProjectChangeRequest", { PHProjectChangeRequest(project: $0) } as @MainActor @Sendable (PHProject) -> PHProjectChangeRequest, главныйАктор: true)
        добавить("Photos.PHProjectChangeRequest.projectExtensionData(PHProjectChangeRequest)", "Foundation.Data", "{ $0.projectExtensionData } as @MainActor @Sendable (PHProjectChangeRequest) -> Foundation.Data", { $0.projectExtensionData } as @MainActor @Sendable (PHProjectChangeRequest) -> Foundation.Data, главныйАктор: true)
        добавитьИзменение("Photos.PHProjectChangeRequest.projectExtensionData(PHProjectChangeRequest,Foundation.Data) set", "Void", "{ $0.projectExtensionData = $1 } as @MainActor @Sendable (inout PHProjectChangeRequest, Foundation.Data) -> Void", { $0.projectExtensionData = $1 } as @MainActor @Sendable (inout PHProjectChangeRequest, Foundation.Data) -> Void, главныйАктор: true)
        добавить("Photos.PHProjectChangeRequest.title(PHProjectChangeRequest)", "String", "{ $0.title } as @MainActor @Sendable (PHProjectChangeRequest) -> String", { $0.title } as @MainActor @Sendable (PHProjectChangeRequest) -> String, главныйАктор: true)
        добавитьИзменение("Photos.PHProjectChangeRequest.title(PHProjectChangeRequest,String) set", "Void", "{ $0.title = $1 } as @MainActor @Sendable (inout PHProjectChangeRequest, String) -> Void", { $0.title = $1 } as @MainActor @Sendable (inout PHProjectChangeRequest, String) -> Void, главныйАктор: true)
    }
}
#endif
