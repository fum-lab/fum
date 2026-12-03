// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ObjectiveC
import Quartz

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9fd1fc76907b8eefc5b74422_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Quartz.NSObject.imageRepresentationType(ObjectiveC.NSObject)", "String?", "{ $0.imageRepresentationType() } as @MainActor @Sendable (ObjectiveC.NSObject) -> String?", { $0.imageRepresentationType() } as @MainActor @Sendable (ObjectiveC.NSObject) -> String?, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("Quartz.NSObject.imageSubtitle(ObjectiveC.NSObject)", "String?", "{ $0.imageSubtitle() } as @MainActor @Sendable (ObjectiveC.NSObject) -> String?", { $0.imageSubtitle() } as @MainActor @Sendable (ObjectiveC.NSObject) -> String?, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("Quartz.NSObject.imageTitle(ObjectiveC.NSObject)", "String?", "{ $0.imageTitle() } as @MainActor @Sendable (ObjectiveC.NSObject) -> String?", { $0.imageTitle() } as @MainActor @Sendable (ObjectiveC.NSObject) -> String?, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("Quartz.NSObject.imageUID(ObjectiveC.NSObject)", "String?", "{ $0.imageUID() } as @MainActor @Sendable (ObjectiveC.NSObject) -> String?", { $0.imageUID() } as @MainActor @Sendable (ObjectiveC.NSObject) -> String?, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("Quartz.NSObject.imageVersion(ObjectiveC.NSObject)", "Int", "{ $0.imageVersion() } as @MainActor @Sendable (ObjectiveC.NSObject) -> Int", { $0.imageVersion() } as @MainActor @Sendable (ObjectiveC.NSObject) -> Int, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("Quartz.NSObject.isSelectable(ObjectiveC.NSObject)", "Bool", "{ $0.isSelectable } as @MainActor @Sendable (ObjectiveC.NSObject) -> Bool", { $0.isSelectable } as @MainActor @Sendable (ObjectiveC.NSObject) -> Bool, зависимости: ["ObjectiveC"], главныйАктор: true)
    }
}
#endif
