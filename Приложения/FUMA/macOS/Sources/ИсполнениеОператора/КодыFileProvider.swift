// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import FileProvider
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыFileProvider() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("FileProvider.NSFileProviderContentPolicy.rawValue(NSFileProviderContentPolicy)", "Int", "{ $0.rawValue } as @Sendable (NSFileProviderContentPolicy) -> Int", { $0.rawValue } as @Sendable (NSFileProviderContentPolicy) -> Int)
        добавить("FileProvider.NSFileProviderCreateItemOptions.rawValue(NSFileProviderCreateItemOptions)", "UInt", "{ $0.rawValue } as @Sendable (NSFileProviderCreateItemOptions) -> UInt", { $0.rawValue } as @Sendable (NSFileProviderCreateItemOptions) -> UInt)
        добавить("FileProvider.NSFileProviderDeleteItemOptions.rawValue(NSFileProviderDeleteItemOptions)", "UInt", "{ $0.rawValue } as @Sendable (NSFileProviderDeleteItemOptions) -> UInt", { $0.rawValue } as @Sendable (NSFileProviderDeleteItemOptions) -> UInt)
        добавить("FileProvider.NSFileProviderDomain.TestingModes.rawValue(NSFileProviderDomain.TestingModes)", "UInt", "{ $0.rawValue } as @Sendable (NSFileProviderDomain.TestingModes) -> UInt", { $0.rawValue } as @Sendable (NSFileProviderDomain.TestingModes) -> UInt)
        добавить("FileProvider.NSFileProviderDomainIdentifier.rawValue(NSFileProviderDomainIdentifier)", "String", "{ $0.rawValue } as @Sendable (NSFileProviderDomainIdentifier) -> String", { $0.rawValue } as @Sendable (NSFileProviderDomainIdentifier) -> String)
        добавить("FileProvider.NSFileProviderError.Code.rawValue(NSFileProviderError.Code)", "Int", "{ $0.rawValue } as @Sendable (NSFileProviderError.Code) -> Int", { $0.rawValue } as @Sendable (NSFileProviderError.Code) -> Int)
        добавить("FileProvider.NSFileProviderExtensionActionIdentifier.rawValue(NSFileProviderExtensionActionIdentifier)", "String", "{ $0.rawValue } as @Sendable (NSFileProviderExtensionActionIdentifier) -> String", { $0.rawValue } as @Sendable (NSFileProviderExtensionActionIdentifier) -> String)
        добавить("FileProvider.NSFileProviderFetchContentsOptions.rawValue(NSFileProviderFetchContentsOptions)", "UInt", "{ $0.rawValue } as @Sendable (NSFileProviderFetchContentsOptions) -> UInt", { $0.rawValue } as @Sendable (NSFileProviderFetchContentsOptions) -> UInt)
        добавить("FileProvider.NSFileProviderFileSystemFlags.rawValue(NSFileProviderFileSystemFlags)", "UInt", "{ $0.rawValue } as @Sendable (NSFileProviderFileSystemFlags) -> UInt", { $0.rawValue } as @Sendable (NSFileProviderFileSystemFlags) -> UInt)
        добавить("FileProvider.NSFileProviderItemCapabilities.rawValue(NSFileProviderItemCapabilities)", "UInt", "{ $0.rawValue } as @Sendable (NSFileProviderItemCapabilities) -> UInt", { $0.rawValue } as @Sendable (NSFileProviderItemCapabilities) -> UInt)
        добавить("FileProvider.NSFileProviderItemDecorationIdentifier.rawValue(NSFileProviderItemDecorationIdentifier)", "String", "{ $0.rawValue } as @Sendable (NSFileProviderItemDecorationIdentifier) -> String", { $0.rawValue } as @Sendable (NSFileProviderItemDecorationIdentifier) -> String)
        добавить("FileProvider.NSFileProviderItemFields.rawValue(NSFileProviderItemFields)", "UInt", "{ $0.rawValue } as @Sendable (NSFileProviderItemFields) -> UInt", { $0.rawValue } as @Sendable (NSFileProviderItemFields) -> UInt)
        добавить("FileProvider.NSFileProviderItemIdentifier.rawValue(NSFileProviderItemIdentifier)", "String", "{ $0.rawValue } as @Sendable (NSFileProviderItemIdentifier) -> String", { $0.rawValue } as @Sendable (NSFileProviderItemIdentifier) -> String)
        добавить("FileProvider.NSFileProviderKnownFolders.rawValue(NSFileProviderKnownFolders)", "UInt", "{ $0.rawValue } as @Sendable (NSFileProviderKnownFolders) -> UInt", { $0.rawValue } as @Sendable (NSFileProviderKnownFolders) -> UInt)
        добавить("FileProvider.NSFileProviderManager.DisconnectionOptions.rawValue(NSFileProviderManager.DisconnectionOptions)", "UInt", "{ $0.rawValue } as @Sendable (NSFileProviderManager.DisconnectionOptions) -> UInt", { $0.rawValue } as @Sendable (NSFileProviderManager.DisconnectionOptions) -> UInt)
        добавить("FileProvider.NSFileProviderManager.DomainRemovalMode.rawValue(NSFileProviderManager.DomainRemovalMode)", "Int", "{ $0.rawValue } as @Sendable (NSFileProviderManager.DomainRemovalMode) -> Int", { $0.rawValue } as @Sendable (NSFileProviderManager.DomainRemovalMode) -> Int)
        добавить("FileProvider.NSFileProviderMaterializationFlags.rawValue(NSFileProviderMaterializationFlags)", "UInt", "{ $0.rawValue } as @Sendable (NSFileProviderMaterializationFlags) -> UInt", { $0.rawValue } as @Sendable (NSFileProviderMaterializationFlags) -> UInt)
        добавить("FileProvider.NSFileProviderModifyItemOptions.rawValue(NSFileProviderModifyItemOptions)", "UInt", "{ $0.rawValue } as @Sendable (NSFileProviderModifyItemOptions) -> UInt", { $0.rawValue } as @Sendable (NSFileProviderModifyItemOptions) -> UInt)
        добавить("FileProvider.NSFileProviderNamespacePolicy.rawValue(NSFileProviderNamespacePolicy)", "Int", "{ $0.rawValue } as @Sendable (NSFileProviderNamespacePolicy) -> Int", { $0.rawValue } as @Sendable (NSFileProviderNamespacePolicy) -> Int)
        добавить("FileProvider.NSFileProviderTestingOperationSide.rawValue(NSFileProviderTestingOperationSide)", "UInt", "{ $0.rawValue } as @Sendable (NSFileProviderTestingOperationSide) -> UInt", { $0.rawValue } as @Sendable (NSFileProviderTestingOperationSide) -> UInt)
        добавить("FileProvider.NSFileProviderTestingOperationType.rawValue(NSFileProviderTestingOperationType)", "Int", "{ $0.rawValue } as @Sendable (NSFileProviderTestingOperationType) -> Int", { $0.rawValue } as @Sendable (NSFileProviderTestingOperationType) -> Int)
        добавить("FileProvider.NSFileProviderUserInfoKey.rawValue(NSFileProviderUserInfoKey)", "String", "{ $0.rawValue } as @Sendable (NSFileProviderUserInfoKey) -> String", { $0.rawValue } as @Sendable (NSFileProviderUserInfoKey) -> String)
        добавить("FileProvider.NSFileProviderVolumeUnsupportedReason.rawValue(NSFileProviderVolumeUnsupportedReason)", "UInt", "{ $0.rawValue } as @Sendable (NSFileProviderVolumeUnsupportedReason) -> UInt", { $0.rawValue } as @Sendable (NSFileProviderVolumeUnsupportedReason) -> UInt)
    }
}
#endif
