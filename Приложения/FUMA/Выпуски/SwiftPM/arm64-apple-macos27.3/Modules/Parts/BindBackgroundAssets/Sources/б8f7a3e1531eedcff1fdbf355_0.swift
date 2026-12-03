// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import BackgroundAssets
import Foundation
import System

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б8f7a3e1531eedcff1fdbf355_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("BackgroundAssets.AssetPackManager.descriptor(AssetPackManager,System.FilePath,String?) throws", "System.FileDescriptor", "{ try $0.descriptor(for: $1, searchingInAssetPackWithID: $2) } as @Sendable (AssetPackManager, System.FilePath, String?) throws -> System.FileDescriptor", { try $0.descriptor(for: $1, searchingInAssetPackWithID: $2) } as @Sendable (AssetPackManager, System.FilePath, String?) throws -> System.FileDescriptor, зависимости: ["System"])
        добавить("BackgroundAssets.AssetPackManager.url(AssetPackManager,System.FilePath) throws", "Foundation.URL", "{ try $0.url(for: $1) } as @Sendable (AssetPackManager, System.FilePath) throws -> Foundation.URL", { try $0.url(for: $1) } as @Sendable (AssetPackManager, System.FilePath) throws -> Foundation.URL, зависимости: ["System"])
        добавить("BackgroundAssets.ManagedBackgroundAssetsError.fileNotFound(at:System.FilePath)", "ManagedBackgroundAssetsError", "{ ManagedBackgroundAssetsError.fileNotFound(at: $0) } as @Sendable (System.FilePath) -> ManagedBackgroundAssetsError", { ManagedBackgroundAssetsError.fileNotFound(at: $0) } as @Sendable (System.FilePath) -> ManagedBackgroundAssetsError, зависимости: ["System"])
    }
}
#endif
