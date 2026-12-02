// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Combine
import Foundation
import GroupActivities

extension КаталогAPI {
    mutating func модуль206() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GroupActivities.GroupStateObserver.objectWillChange(GroupStateObserver)", "Combine.ObservableObjectPublisher", "{ $0.objectWillChange } as @MainActor @Sendable (GroupStateObserver) -> Combine.ObservableObjectPublisher", { $0.objectWillChange } as @MainActor @Sendable (GroupStateObserver) -> Combine.ObservableObjectPublisher, зависимости: ["Combine"], главныйАктор: true)
    }
}
