// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreData
import CoreSpotlight
import Foundation

extension КаталогAPI {
    mutating func б5a95e01efd02e9757623f7b6() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreData.NSCoreDataCoreSpotlightDelegate.attributeSet(NSCoreDataCoreSpotlightDelegate,NSManagedObject)", "CoreSpotlight.CSSearchableItemAttributeSet?", "{ $0.attributeSet(for: $1) } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate, NSManagedObject) -> CoreSpotlight.CSSearchableItemAttributeSet?", { $0.attributeSet(for: $1) } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate, NSManagedObject) -> CoreSpotlight.CSSearchableItemAttributeSet?, зависимости: ["CoreSpotlight"], главныйАктор: true)
    }
}
