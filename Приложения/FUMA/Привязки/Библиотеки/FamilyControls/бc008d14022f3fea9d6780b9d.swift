// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Combine
import FamilyControls
import Foundation

extension КаталогAPI {
    mutating func бc008d14022f3fea9d6780b9d() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FamilyControls.AuthorizationCenter.objectWillChange(AuthorizationCenter)", "Combine.ObservableObjectPublisher", "{ $0.objectWillChange } as @MainActor @Sendable (AuthorizationCenter) -> Combine.ObservableObjectPublisher", { $0.objectWillChange } as @MainActor @Sendable (AuthorizationCenter) -> Combine.ObservableObjectPublisher, зависимости: ["Combine"], главныйАктор: true)
    }
}
