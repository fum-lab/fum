// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreData
import CoreSpotlight
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5a95e01efd02e9757623f7b6_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreData.NSCoreDataCoreSpotlightDelegate.attributeSet(NSCoreDataCoreSpotlightDelegate,NSManagedObject)", "CoreSpotlight.CSSearchableItemAttributeSet?", "{ $0.attributeSet(for: $1) } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate, NSManagedObject) -> CoreSpotlight.CSSearchableItemAttributeSet?", { $0.attributeSet(for: $1) } as @MainActor @Sendable (NSCoreDataCoreSpotlightDelegate, NSManagedObject) -> CoreSpotlight.CSSearchableItemAttributeSet?, зависимости: ["CoreSpotlight"], главныйАктор: true)
    }
}
#endif
