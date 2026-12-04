// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import FinderSync
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б160dfc8b2d61286af69d09dc_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FinderSync.FIFinderSyncController.default()", "FIFinderSyncController", "{ FIFinderSyncController.`default`() } as @MainActor @Sendable () -> FIFinderSyncController", { FIFinderSyncController.`default`() } as @MainActor @Sendable () -> FIFinderSyncController, главныйАктор: true)
        добавить("FinderSync.FIFinderSyncController.isExtensionEnabled()", "Bool", "{ FIFinderSyncController.isExtensionEnabled } as @Sendable () -> Bool", { FIFinderSyncController.isExtensionEnabled } as @Sendable () -> Bool)
        добавить("FinderSync.FIFinderSyncController.lastUsedDateForItem(FIFinderSyncController,Foundation.URL)", "Foundation.Date?", "{ $0.lastUsedDateForItem(with: $1) } as @MainActor @Sendable (FIFinderSyncController, Foundation.URL) -> Foundation.Date?", { $0.lastUsedDateForItem(with: $1) } as @MainActor @Sendable (FIFinderSyncController, Foundation.URL) -> Foundation.Date?, главныйАктор: true)
        добавить("FinderSync.FIFinderSyncController.selectedItemURLs(FIFinderSyncController)", "[Foundation.URL]?", "{ $0.selectedItemURLs() } as @MainActor @Sendable (FIFinderSyncController) -> [Foundation.URL]?", { $0.selectedItemURLs() } as @MainActor @Sendable (FIFinderSyncController) -> [Foundation.URL]?, главныйАктор: true)
        добавить("FinderSync.FIFinderSyncController.setBadgeIdentifier(FIFinderSyncController,String,Foundation.URL)", "Void", "{ $0.setBadgeIdentifier($1, for: $2) } as @MainActor @Sendable (FIFinderSyncController, String, Foundation.URL) -> Void", { $0.setBadgeIdentifier($1, for: $2) } as @MainActor @Sendable (FIFinderSyncController, String, Foundation.URL) -> Void, главныйАктор: true)
        добавить("FinderSync.FIFinderSyncController.showExtensionManagementInterface()", "Void", "{ FIFinderSyncController.showExtensionManagementInterface() } as @Sendable () -> Void", { FIFinderSyncController.showExtensionManagementInterface() } as @Sendable () -> Void)
        добавить("FinderSync.FIFinderSyncController.tagDataForItem(FIFinderSyncController,Foundation.URL)", "Foundation.Data?", "{ $0.tagDataForItem(with: $1) } as @MainActor @Sendable (FIFinderSyncController, Foundation.URL) -> Foundation.Data?", { $0.tagDataForItem(with: $1) } as @MainActor @Sendable (FIFinderSyncController, Foundation.URL) -> Foundation.Data?, главныйАктор: true)
        добавить("FinderSync.FIFinderSyncController.targetedURL(FIFinderSyncController)", "Foundation.URL?", "{ $0.targetedURL() } as @MainActor @Sendable (FIFinderSyncController) -> Foundation.URL?", { $0.targetedURL() } as @MainActor @Sendable (FIFinderSyncController) -> Foundation.URL?, главныйАктор: true)
        добавить("FinderSync.FIMenuKind.!=(FIMenuKind,FIMenuKind)", "Bool", "{ $0 != $1 } as @Sendable (FIMenuKind, FIMenuKind) -> Bool", { $0 != $1 } as @Sendable (FIMenuKind, FIMenuKind) -> Bool)
        добавить("FinderSync.FIMenuKind.contextualMenuForContainer()", "FIMenuKind", "{ FIMenuKind.contextualMenuForContainer } as @Sendable () -> FIMenuKind", { FIMenuKind.contextualMenuForContainer } as @Sendable () -> FIMenuKind)
        добавить("FinderSync.FIMenuKind.contextualMenuForItems()", "FIMenuKind", "{ FIMenuKind.contextualMenuForItems } as @Sendable () -> FIMenuKind", { FIMenuKind.contextualMenuForItems } as @Sendable () -> FIMenuKind)
        добавить("FinderSync.FIMenuKind.contextualMenuForSidebar()", "FIMenuKind", "{ FIMenuKind.contextualMenuForSidebar } as @Sendable () -> FIMenuKind", { FIMenuKind.contextualMenuForSidebar } as @Sendable () -> FIMenuKind)
        добавить("FinderSync.FIMenuKind.hashValue(FIMenuKind)", "Int", "{ $0.hashValue } as @Sendable (FIMenuKind) -> Int", { $0.hashValue } as @Sendable (FIMenuKind) -> Int)
        добавить("FinderSync.FIMenuKind.init(rawValue:UInt)", "FIMenuKind?", "{ FIMenuKind(rawValue: $0) } as @Sendable (UInt) -> FIMenuKind?", { FIMenuKind(rawValue: $0) } as @Sendable (UInt) -> FIMenuKind?)
        добавить("FinderSync.FIMenuKind.toolbarItemMenu()", "FIMenuKind", "{ FIMenuKind.toolbarItemMenu } as @Sendable () -> FIMenuKind", { FIMenuKind.toolbarItemMenu } as @Sendable () -> FIMenuKind)
    }
}
#endif
