// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import FileProvider
import Foundation

@MainActor func примерFileProvider(_ числа: inout [String: String]) {
    числа["FileProvider.NSFileProviderContentPolicy.init(rawValue:Int)"] = String(NSFileProviderContentPolicy.downloadEagerlyAndKeepDownloaded.rawValue as Int)
    числа["FileProvider.NSFileProviderCreateItemOptions.init(rawValue:UInt)"] = String(NSFileProviderCreateItemOptions.deletionConflicted.rawValue as UInt)
    числа["FileProvider.NSFileProviderDeleteItemOptions.init(rawValue:UInt)"] = String(NSFileProviderDeleteItemOptions.recursive.rawValue as UInt)
    числа["FileProvider.NSFileProviderDomain.TestingModes.init(rawValue:UInt)"] = String(NSFileProviderDomain.TestingModes.alwaysEnabled.rawValue as UInt)
    числа["FileProvider.NSFileProviderError.Code.init(rawValue:Int)"] = String(NSFileProviderError.Code.applicationExtensionNotFound.rawValue as Int)
    числа["FileProvider.NSFileProviderFetchContentsOptions.init(rawValue:UInt)"] = String(NSFileProviderFetchContentsOptions.strictVersioning.rawValue as UInt)
    числа["FileProvider.NSFileProviderFileSystemFlags.init(rawValue:UInt)"] = String(NSFileProviderFileSystemFlags.hidden.rawValue as UInt)
    числа["FileProvider.NSFileProviderItemCapabilities.init(rawValue:UInt)"] = String(NSFileProviderItemCapabilities.allowsAddingSubItems.rawValue as UInt)
    числа["FileProvider.NSFileProviderItemFields.init(rawValue:UInt)"] = String(NSFileProviderItemFields.contentModificationDate.rawValue as UInt)
    числа["FileProvider.NSFileProviderKnownFolders.init(rawValue:UInt)"] = String(NSFileProviderKnownFolders.desktop.rawValue as UInt)
    числа["FileProvider.NSFileProviderManager.DisconnectionOptions.init(rawValue:UInt)"] = String(NSFileProviderManager.DisconnectionOptions.temporary.rawValue as UInt)
    числа["FileProvider.NSFileProviderManager.DomainRemovalMode.init(rawValue:Int)"] = String(NSFileProviderManager.DomainRemovalMode.preserveDirtyUserData.rawValue as Int)
    числа["FileProvider.NSFileProviderMaterializationFlags.init(rawValue:UInt)"] = String(NSFileProviderMaterializationFlags.knownSparseRanges.rawValue as UInt)
    числа["FileProvider.NSFileProviderModifyItemOptions.init(rawValue:UInt)"] = String(NSFileProviderModifyItemOptions.failOnConflict.rawValue as UInt)
    числа["FileProvider.NSFileProviderNamespacePolicy.init(rawValue:Int)"] = String(NSFileProviderNamespacePolicy.inherited.rawValue as Int)
    числа["FileProvider.NSFileProviderTestingOperationSide.init(rawValue:UInt)"] = String(NSFileProviderTestingOperationSide.disk.rawValue as UInt)
    числа["FileProvider.NSFileProviderTestingOperationType.init(rawValue:Int)"] = String(NSFileProviderTestingOperationType.childrenEnumeration.rawValue as Int)
    числа["FileProvider.NSFileProviderVolumeUnsupportedReason.init(rawValue:UInt)"] = String(NSFileProviderVolumeUnsupportedReason.network.rawValue as UInt)
}
