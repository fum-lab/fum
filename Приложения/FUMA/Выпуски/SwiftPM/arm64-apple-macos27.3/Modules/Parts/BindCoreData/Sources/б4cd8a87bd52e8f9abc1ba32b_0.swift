// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreData
import Foundation
import ObjectiveC

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4cd8a87bd52e8f9abc1ba32b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreData.NSPersistentStoreDescription.options(NSPersistentStoreDescription)", "[String : ObjectiveC.NSObject]", "{ $0.options } as @MainActor @Sendable (NSPersistentStoreDescription) -> [String : ObjectiveC.NSObject]", { $0.options } as @MainActor @Sendable (NSPersistentStoreDescription) -> [String : ObjectiveC.NSObject], зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("CoreData.NSPersistentStoreDescription.setOption(NSPersistentStoreDescription,ObjectiveC.NSObject?,String)", "Void", "{ $0.setOption($1, forKey: $2) } as @MainActor @Sendable (NSPersistentStoreDescription, ObjectiveC.NSObject?, String) -> Void", { $0.setOption($1, forKey: $2) } as @MainActor @Sendable (NSPersistentStoreDescription, ObjectiveC.NSObject?, String) -> Void, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("CoreData.NSPersistentStoreDescription.setValue(NSPersistentStoreDescription,ObjectiveC.NSObject?,String)", "Void", "{ $0.setValue($1, forPragmaNamed: $2) } as @MainActor @Sendable (NSPersistentStoreDescription, ObjectiveC.NSObject?, String) -> Void", { $0.setValue($1, forPragmaNamed: $2) } as @MainActor @Sendable (NSPersistentStoreDescription, ObjectiveC.NSObject?, String) -> Void, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("CoreData.NSPersistentStoreDescription.sqlitePragmas(NSPersistentStoreDescription)", "[String : ObjectiveC.NSObject]", "{ $0.sqlitePragmas } as @MainActor @Sendable (NSPersistentStoreDescription) -> [String : ObjectiveC.NSObject]", { $0.sqlitePragmas } as @MainActor @Sendable (NSPersistentStoreDescription) -> [String : ObjectiveC.NSObject], зависимости: ["ObjectiveC"], главныйАктор: true)
    }
}
#endif
