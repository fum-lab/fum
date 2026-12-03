// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Combine
import CoreData
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9ab5a457639c02abebdf9ba6_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreData.NSManagedObject.objectWillChange(NSManagedObject)", "Combine.ObservableObjectPublisher", "{ $0.objectWillChange } as @MainActor @Sendable (NSManagedObject) -> Combine.ObservableObjectPublisher", { $0.objectWillChange } as @MainActor @Sendable (NSManagedObject) -> Combine.ObservableObjectPublisher, зависимости: ["Combine"], главныйАктор: true)
    }
}
#endif
