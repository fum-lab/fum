// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import FileProvider
import Foundation

@MainActor func примерFileProvider(_ значения: inout [String: String]) {
    значения["FileProvider.NSFileProviderContentPolicy.init(rawValue:Int)"] = String(NSFileProviderContentPolicy.downloadEagerlyAndKeepDownloaded.rawValue as Int)
    значения["FileProvider.NSFileProviderCreateItemOptions.init(rawValue:UInt)"] = String(NSFileProviderCreateItemOptions.deletionConflicted.rawValue as UInt)
    значения["FileProvider.NSFileProviderDeleteItemOptions.init(rawValue:UInt)"] = String(NSFileProviderDeleteItemOptions.recursive.rawValue as UInt)
    значения["FileProvider.NSFileProviderDomain.TestingModes.init(rawValue:UInt)"] = String(NSFileProviderDomain.TestingModes.alwaysEnabled.rawValue as UInt)
    значения["FileProvider.NSFileProviderDomainIdentifier.init(rawValue:String)"] = подобрать { (n: String) -> String? in NSFileProviderDomainIdentifier(rawValue: n).rawValue }
    значения["FileProvider.NSFileProviderError.Code.init(rawValue:Int)"] = String(NSFileProviderError.Code.applicationExtensionNotFound.rawValue as Int)
    значения["FileProvider.NSFileProviderExtensionActionIdentifier.init(rawValue:String)"] = подобрать { (n: String) -> String? in NSFileProviderExtensionActionIdentifier(rawValue: n).rawValue }
    значения["FileProvider.NSFileProviderFetchContentsOptions.init(rawValue:UInt)"] = String(NSFileProviderFetchContentsOptions.strictVersioning.rawValue as UInt)
    значения["FileProvider.NSFileProviderFileSystemFlags.init(rawValue:UInt)"] = String(NSFileProviderFileSystemFlags.hidden.rawValue as UInt)
    значения["FileProvider.NSFileProviderItemCapabilities.init(rawValue:UInt)"] = String(NSFileProviderItemCapabilities.allowsAddingSubItems.rawValue as UInt)
    значения["FileProvider.NSFileProviderItemDecorationIdentifier.init(rawValue:String)"] = подобрать { (n: String) -> String? in NSFileProviderItemDecorationIdentifier(rawValue: n).rawValue }
    значения["FileProvider.NSFileProviderItemFields.init(rawValue:UInt)"] = String(NSFileProviderItemFields.contentModificationDate.rawValue as UInt)
    значения["FileProvider.NSFileProviderItemIdentifier.init(rawValue:String)"] = String(NSFileProviderItemIdentifier.rootContainer.rawValue as String)
    значения["FileProvider.NSFileProviderKnownFolders.init(rawValue:UInt)"] = String(NSFileProviderKnownFolders.desktop.rawValue as UInt)
    значения["FileProvider.NSFileProviderManager.DisconnectionOptions.init(rawValue:UInt)"] = String(NSFileProviderManager.DisconnectionOptions.temporary.rawValue as UInt)
    значения["FileProvider.NSFileProviderManager.DomainRemovalMode.init(rawValue:Int)"] = String(NSFileProviderManager.DomainRemovalMode.preserveDirtyUserData.rawValue as Int)
    значения["FileProvider.NSFileProviderMaterializationFlags.init(rawValue:UInt)"] = String(NSFileProviderMaterializationFlags.knownSparseRanges.rawValue as UInt)
    значения["FileProvider.NSFileProviderModifyItemOptions.init(rawValue:UInt)"] = String(NSFileProviderModifyItemOptions.failOnConflict.rawValue as UInt)
    значения["FileProvider.NSFileProviderNamespacePolicy.init(rawValue:Int)"] = String(NSFileProviderNamespacePolicy.inherited.rawValue as Int)
    значения["FileProvider.NSFileProviderTestingOperationSide.init(rawValue:UInt)"] = String(NSFileProviderTestingOperationSide.disk.rawValue as UInt)
    значения["FileProvider.NSFileProviderTestingOperationType.init(rawValue:Int)"] = String(NSFileProviderTestingOperationType.childrenEnumeration.rawValue as Int)
    значения["FileProvider.NSFileProviderUserInfoKey.init(rawValue:String)"] = String(NSFileProviderUserInfoKey.experimentID.rawValue as String)
    значения["FileProvider.NSFileProviderVolumeUnsupportedReason.init(rawValue:UInt)"] = String(NSFileProviderVolumeUnsupportedReason.network.rawValue as UInt)
}
