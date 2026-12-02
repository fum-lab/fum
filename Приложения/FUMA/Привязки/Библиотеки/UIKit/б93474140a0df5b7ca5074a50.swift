// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreData
import Foundation
import UIKit

extension КаталогAPI {
    mutating func б93474140a0df5b7ca5074a50() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UIKit.UIManagedDocument.managedObjectContext(UIManagedDocument)", "CoreData.NSManagedObjectContext", "{ $0.managedObjectContext } as @MainActor @Sendable (UIManagedDocument) -> CoreData.NSManagedObjectContext", { $0.managedObjectContext } as @MainActor @Sendable (UIManagedDocument) -> CoreData.NSManagedObjectContext, зависимости: ["CoreData"], главныйАктор: true)
        добавить("UIKit.UIManagedDocument.managedObjectModel(UIManagedDocument)", "CoreData.NSManagedObjectModel", "{ $0.managedObjectModel } as @MainActor @Sendable (UIManagedDocument) -> CoreData.NSManagedObjectModel", { $0.managedObjectModel } as @MainActor @Sendable (UIManagedDocument) -> CoreData.NSManagedObjectModel, зависимости: ["CoreData"], главныйАктор: true)
    }
}
