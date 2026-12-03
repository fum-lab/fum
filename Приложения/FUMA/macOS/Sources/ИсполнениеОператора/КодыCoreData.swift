// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreData
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreData() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreData.NSAttributeType.rawValue(NSAttributeType)", "UInt", "{ $0.rawValue } as @Sendable (NSAttributeType) -> UInt", { $0.rawValue } as @Sendable (NSAttributeType) -> UInt)
        добавить("CoreData.NSBatchDeleteRequestResultType.rawValue(NSBatchDeleteRequestResultType)", "UInt", "{ $0.rawValue } as @Sendable (NSBatchDeleteRequestResultType) -> UInt", { $0.rawValue } as @Sendable (NSBatchDeleteRequestResultType) -> UInt)
        добавить("CoreData.NSBatchInsertRequestResultType.rawValue(NSBatchInsertRequestResultType)", "UInt", "{ $0.rawValue } as @Sendable (NSBatchInsertRequestResultType) -> UInt", { $0.rawValue } as @Sendable (NSBatchInsertRequestResultType) -> UInt)
        добавить("CoreData.NSBatchUpdateRequestResultType.rawValue(NSBatchUpdateRequestResultType)", "UInt", "{ $0.rawValue } as @Sendable (NSBatchUpdateRequestResultType) -> UInt", { $0.rawValue } as @Sendable (NSBatchUpdateRequestResultType) -> UInt)
        добавить("CoreData.NSDeleteRule.rawValue(NSDeleteRule)", "UInt", "{ $0.rawValue } as @Sendable (NSDeleteRule) -> UInt", { $0.rawValue } as @Sendable (NSDeleteRule) -> UInt)
        добавить("CoreData.NSEntityMappingType.rawValue(NSEntityMappingType)", "UInt", "{ $0.rawValue } as @Sendable (NSEntityMappingType) -> UInt", { $0.rawValue } as @Sendable (NSEntityMappingType) -> UInt)
        добавить("CoreData.NSFetchIndexElementType.rawValue(NSFetchIndexElementType)", "UInt", "{ $0.rawValue } as @Sendable (NSFetchIndexElementType) -> UInt", { $0.rawValue } as @Sendable (NSFetchIndexElementType) -> UInt)
        добавить("CoreData.NSFetchRequestResultType.rawValue(NSFetchRequestResultType)", "UInt", "{ $0.rawValue } as @Sendable (NSFetchRequestResultType) -> UInt", { $0.rawValue } as @Sendable (NSFetchRequestResultType) -> UInt)
        добавить("CoreData.NSFetchedResultsChangeType.rawValue(NSFetchedResultsChangeType)", "UInt", "{ $0.rawValue } as @Sendable (NSFetchedResultsChangeType) -> UInt", { $0.rawValue } as @Sendable (NSFetchedResultsChangeType) -> UInt)
        добавить("CoreData.NSManagedObjectContextConcurrencyType.rawValue(NSManagedObjectContextConcurrencyType)", "UInt", "{ $0.rawValue } as @Sendable (NSManagedObjectContextConcurrencyType) -> UInt", { $0.rawValue } as @Sendable (NSManagedObjectContextConcurrencyType) -> UInt)
        добавить("CoreData.NSMergePolicyType.rawValue(NSMergePolicyType)", "UInt", "{ $0.rawValue } as @Sendable (NSMergePolicyType) -> UInt", { $0.rawValue } as @Sendable (NSMergePolicyType) -> UInt)
        добавить("CoreData.NSPersistentCloudKitContainer.EventType.rawValue(NSPersistentCloudKitContainer.EventType)", "Int", "{ $0.rawValue } as @Sendable (NSPersistentCloudKitContainer.EventType) -> Int", { $0.rawValue } as @Sendable (NSPersistentCloudKitContainer.EventType) -> Int)
        добавить("CoreData.NSPersistentCloudKitContainerEventResult.ResultType.rawValue(NSPersistentCloudKitContainerEventResult.ResultType)", "Int", "{ $0.rawValue } as @Sendable (NSPersistentCloudKitContainerEventResult.ResultType) -> Int", { $0.rawValue } as @Sendable (NSPersistentCloudKitContainerEventResult.ResultType) -> Int)
        добавить("CoreData.NSPersistentCloudKitContainerSchemaInitializationOptions.rawValue(NSPersistentCloudKitContainerSchemaInitializationOptions)", "UInt", "{ $0.rawValue } as @Sendable (NSPersistentCloudKitContainerSchemaInitializationOptions) -> UInt", { $0.rawValue } as @Sendable (NSPersistentCloudKitContainerSchemaInitializationOptions) -> UInt)
        добавить("CoreData.NSPersistentHistoryChangeType.rawValue(NSPersistentHistoryChangeType)", "Int", "{ $0.rawValue } as @Sendable (NSPersistentHistoryChangeType) -> Int", { $0.rawValue } as @Sendable (NSPersistentHistoryChangeType) -> Int)
        добавить("CoreData.NSPersistentHistoryResultType.rawValue(NSPersistentHistoryResultType)", "Int", "{ $0.rawValue } as @Sendable (NSPersistentHistoryResultType) -> Int", { $0.rawValue } as @Sendable (NSPersistentHistoryResultType) -> Int)
        добавить("CoreData.NSPersistentStoreRequestType.rawValue(NSPersistentStoreRequestType)", "UInt", "{ $0.rawValue } as @Sendable (NSPersistentStoreRequestType) -> UInt", { $0.rawValue } as @Sendable (NSPersistentStoreRequestType) -> UInt)
        добавить("CoreData.NSSnapshotEventType.rawValue(NSSnapshotEventType)", "UInt", "{ $0.rawValue } as @Sendable (NSSnapshotEventType) -> UInt", { $0.rawValue } as @Sendable (NSSnapshotEventType) -> UInt)
    }
}
#endif
