// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ManagedSettings

extension КаталогAPI {
    mutating func б40419567de5e9c5e52f2e7bb() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ManagedSettings.ManagedSettingsStore.effectiveDenyExplicitContent(ManagedSettingsStore)", "Bool", "{ $0.effectiveDenyExplicitContent } as @MainActor @Sendable (ManagedSettingsStore) -> Bool", { $0.effectiveDenyExplicitContent } as @MainActor @Sendable (ManagedSettingsStore) -> Bool, главныйАктор: true)
        добавить("ManagedSettings.ManagedSettingsStore.effectiveMaximumMovieRating(ManagedSettingsStore)", "Int", "{ $0.effectiveMaximumMovieRating } as @MainActor @Sendable (ManagedSettingsStore) -> Int", { $0.effectiveMaximumMovieRating } as @MainActor @Sendable (ManagedSettingsStore) -> Int, главныйАктор: true)
        добавить("ManagedSettings.ManagedSettingsStore.effectiveMaximumTVShowRating(ManagedSettingsStore)", "Int", "{ $0.effectiveMaximumTVShowRating } as @MainActor @Sendable (ManagedSettingsStore) -> Int", { $0.effectiveMaximumTVShowRating } as @MainActor @Sendable (ManagedSettingsStore) -> Int, главныйАктор: true)
        добавить("ManagedSettings.ManagedSettingsStore.init()", "ManagedSettingsStore", "{ ManagedSettingsStore() } as @MainActor @Sendable () -> ManagedSettingsStore", { ManagedSettingsStore() } as @MainActor @Sendable () -> ManagedSettingsStore, главныйАктор: true)
    }
}
