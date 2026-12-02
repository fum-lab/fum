// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Combine
import CoreData
import Foundation

extension КаталогAPI {
    mutating func б9ab5a457639c02abebdf9ba6() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreData.NSManagedObject.objectWillChange(NSManagedObject)", "Combine.ObservableObjectPublisher", "{ $0.objectWillChange } as @MainActor @Sendable (NSManagedObject) -> Combine.ObservableObjectPublisher", { $0.objectWillChange } as @MainActor @Sendable (NSManagedObject) -> Combine.ObservableObjectPublisher, зависимости: ["Combine"], главныйАктор: true)
    }
}
