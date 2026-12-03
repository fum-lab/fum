// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreData
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc7388d5dff040ead9bfac6f4_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreData.NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage.historyToken(NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage)", "NSPersistentHistoryToken?", "{ $0.historyToken } as @Sendable (NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage) -> NSPersistentHistoryToken?", { $0.historyToken } as @Sendable (NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage) -> NSPersistentHistoryToken?)
        добавить("CoreData.NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage.makeMessage(Foundation.Notification)", "NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage?", "{ NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage.makeMessage($0) } as @MainActor @Sendable (Foundation.Notification) -> NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage?", { NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage.makeMessage($0) } as @MainActor @Sendable (Foundation.Notification) -> NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage?, главныйАктор: true)
        добавить("CoreData.NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage.makeNotification(NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage)", "Foundation.Notification", "{ NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage.makeNotification($0) } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage) -> Foundation.Notification", { NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage.makeNotification($0) } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage) -> Foundation.Notification, главныйАктор: true)
        добавить("CoreData.NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage.storeUUID(NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage)", "String", "{ $0.storeUUID } as @Sendable (NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage) -> String", { $0.storeUUID } as @Sendable (NSCoreDataCoreSpotlightDelegate.IndexDidUpdateMessage) -> String)
        добавитьОжидание("CoreData.NSCoreDataCoreSpotlightDelegate.deleteSpotlightIndex(NSCoreDataCoreSpotlightDelegate) async throws", "Void", "{ try await $0.deleteSpotlightIndex() } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate) async throws -> Void", { try await $0.deleteSpotlightIndex() } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate) async throws -> Void, главныйАктор: true)
        добавить("CoreData.NSCoreDataCoreSpotlightDelegate.domainIdentifier(NSCoreDataCoreSpotlightDelegate)", "String", "{ $0.domainIdentifier() } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate) -> String", { $0.domainIdentifier() } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate) -> String, главныйАктор: true)
        добавить("CoreData.NSCoreDataCoreSpotlightDelegate.indexName(NSCoreDataCoreSpotlightDelegate)", "String?", "{ $0.indexName() } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate) -> String?", { $0.indexName() } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate) -> String?, главныйАктор: true)
        добавить("CoreData.NSCoreDataCoreSpotlightDelegate.init(forStoreWith:NSPersistentStoreDescription,coordinator:NSPersistentStoreCoordinator)", "NSCoreDataCoreSpotlightDelegate", "{ NSCoreDataCoreSpotlightDelegate(forStoreWith: $0, coordinator: $1) } as @MainActor @Sendable (NSPersistentStoreDescription, NSPersistentStoreCoordinator) -> NSCoreDataCoreSpotlightDelegate", { NSCoreDataCoreSpotlightDelegate(forStoreWith: $0, coordinator: $1) } as @MainActor @Sendable (NSPersistentStoreDescription, NSPersistentStoreCoordinator) -> NSCoreDataCoreSpotlightDelegate, главныйАктор: true)
        добавить("CoreData.NSCoreDataCoreSpotlightDelegate.isIndexingEnabled(NSCoreDataCoreSpotlightDelegate)", "Bool", "{ $0.isIndexingEnabled } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate) -> Bool", { $0.isIndexingEnabled } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate) -> Bool, главныйАктор: true)
        добавить("CoreData.NSCoreDataCoreSpotlightDelegate.startSpotlightIndexing(NSCoreDataCoreSpotlightDelegate)", "Void", "{ $0.startSpotlightIndexing() } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate) -> Void", { $0.startSpotlightIndexing() } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate) -> Void, главныйАктор: true)
        добавить("CoreData.NSCoreDataCoreSpotlightDelegate.stopSpotlightIndexing(NSCoreDataCoreSpotlightDelegate)", "Void", "{ $0.stopSpotlightIndexing() } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate) -> Void", { $0.stopSpotlightIndexing() } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate) -> Void, главныйАктор: true)
        добавить("CoreData.NSCoreDataCoreSpotlightExporter() get", "String", "{ CoreData.NSCoreDataCoreSpotlightExporter } as @Sendable () -> String", { CoreData.NSCoreDataCoreSpotlightExporter } as @Sendable () -> String)
        добавить("CoreData.NSPersistentStore.coreSpotlightExporter(NSPersistentStore)", "NSCoreDataCoreSpotlightDelegate", "{ $0.coreSpotlightExporter } as @MainActor @Sendable (NSPersistentStore) -> NSCoreDataCoreSpotlightDelegate", { $0.coreSpotlightExporter } as @MainActor @Sendable (NSPersistentStore) -> NSCoreDataCoreSpotlightDelegate, главныйАктор: true)
    }
}
#endif
