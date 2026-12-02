// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Combine
import Foundation
import ManagedSettings

extension КаталогAPI {
    mutating func б2650cfdfb29ea14e72fa5a2b() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ManagedSettings.ManagedSettingsStore.objectWillChange(ManagedSettingsStore)", "Combine.ObservableObjectPublisher", "{ $0.objectWillChange } as @MainActor @Sendable (ManagedSettingsStore) -> Combine.ObservableObjectPublisher", { $0.objectWillChange } as @MainActor @Sendable (ManagedSettingsStore) -> Combine.ObservableObjectPublisher, зависимости: ["Combine"], главныйАктор: true)
    }
}
