// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import CoreData
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б8031d2a3ef767f26bac52d2e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppKit.NSObjectController.managedObjectContext(NSObjectController)", "CoreData.NSManagedObjectContext?", "{ $0.managedObjectContext } as @MainActor @Sendable (NSObjectController) -> CoreData.NSManagedObjectContext?", { $0.managedObjectContext } as @MainActor @Sendable (NSObjectController) -> CoreData.NSManagedObjectContext?, зависимости: ["CoreData"], главныйАктор: true)
        добавитьИзменение("AppKit.NSObjectController.managedObjectContext(NSObjectController,CoreData.NSManagedObjectContext?) set", "Void", "{ $0.managedObjectContext = $1 } as @MainActor @Sendable (inout NSObjectController, CoreData.NSManagedObjectContext?) -> Void", { $0.managedObjectContext = $1 } as @MainActor @Sendable (inout NSObjectController, CoreData.NSManagedObjectContext?) -> Void, зависимости: ["CoreData"], главныйАктор: true)
        добавить("AppKit.NSPersistentDocument.managedObjectContext(NSPersistentDocument)", "CoreData.NSManagedObjectContext?", "{ $0.managedObjectContext } as @MainActor @Sendable (NSPersistentDocument) -> CoreData.NSManagedObjectContext?", { $0.managedObjectContext } as @MainActor @Sendable (NSPersistentDocument) -> CoreData.NSManagedObjectContext?, зависимости: ["CoreData"], главныйАктор: true)
        добавитьИзменение("AppKit.NSPersistentDocument.managedObjectContext(NSPersistentDocument,CoreData.NSManagedObjectContext?) set", "Void", "{ $0.managedObjectContext = $1 } as @MainActor @Sendable (inout NSPersistentDocument, CoreData.NSManagedObjectContext?) -> Void", { $0.managedObjectContext = $1 } as @MainActor @Sendable (inout NSPersistentDocument, CoreData.NSManagedObjectContext?) -> Void, зависимости: ["CoreData"], главныйАктор: true)
        добавить("AppKit.NSPersistentDocument.managedObjectModel(NSPersistentDocument)", "CoreData.NSManagedObjectModel?", "{ $0.managedObjectModel } as @MainActor @Sendable (NSPersistentDocument) -> CoreData.NSManagedObjectModel?", { $0.managedObjectModel } as @MainActor @Sendable (NSPersistentDocument) -> CoreData.NSManagedObjectModel?, зависимости: ["CoreData"], главныйАктор: true)
        добавить("AppKit.NSPredicateEditorRowTemplate.templates(withAttributeKeyPaths:[String],in:CoreData.NSEntityDescription)", "[NSPredicateEditorRowTemplate]", "{ NSPredicateEditorRowTemplate.templates(withAttributeKeyPaths: $0, in: $1) } as @MainActor @Sendable ([String], CoreData.NSEntityDescription) -> [NSPredicateEditorRowTemplate]", { NSPredicateEditorRowTemplate.templates(withAttributeKeyPaths: $0, in: $1) } as @MainActor @Sendable ([String], CoreData.NSEntityDescription) -> [NSPredicateEditorRowTemplate], зависимости: ["CoreData"], главныйАктор: true)
    }
}
#endif
