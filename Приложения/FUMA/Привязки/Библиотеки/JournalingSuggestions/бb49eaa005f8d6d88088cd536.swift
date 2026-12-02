// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import HealthKit
import JournalingSuggestions

extension КаталогAPI {
    mutating func бb49eaa005f8d6d88088cd536() {
        часть0()
    }

    private mutating func часть0() {
        добавить("JournalingSuggestions.JournalingSuggestion.StateOfMind.state(JournalingSuggestion.StateOfMind)", "HealthKit.HKStateOfMind", "{ $0.state } as @MainActor @Sendable (JournalingSuggestion.StateOfMind) -> HealthKit.HKStateOfMind", { $0.state } as @MainActor @Sendable (JournalingSuggestion.StateOfMind) -> HealthKit.HKStateOfMind, зависимости: ["HealthKit"], главныйАктор: true)
        добавить("JournalingSuggestions.JournalingSuggestion.Workout.Details.activeEnergyBurned(JournalingSuggestion.Workout.Details)", "HealthKit.HKQuantity?", "{ $0.activeEnergyBurned } as @MainActor @Sendable (JournalingSuggestion.Workout.Details) -> HealthKit.HKQuantity?", { $0.activeEnergyBurned } as @MainActor @Sendable (JournalingSuggestion.Workout.Details) -> HealthKit.HKQuantity?, зависимости: ["HealthKit"], главныйАктор: true)
        добавить("JournalingSuggestions.JournalingSuggestion.Workout.Details.averageHeartRate(JournalingSuggestion.Workout.Details)", "HealthKit.HKQuantity?", "{ $0.averageHeartRate } as @MainActor @Sendable (JournalingSuggestion.Workout.Details) -> HealthKit.HKQuantity?", { $0.averageHeartRate } as @MainActor @Sendable (JournalingSuggestion.Workout.Details) -> HealthKit.HKQuantity?, зависимости: ["HealthKit"], главныйАктор: true)
        добавить("JournalingSuggestions.JournalingSuggestion.Workout.Details.distance(JournalingSuggestion.Workout.Details)", "HealthKit.HKQuantity?", "{ $0.distance } as @MainActor @Sendable (JournalingSuggestion.Workout.Details) -> HealthKit.HKQuantity?", { $0.distance } as @MainActor @Sendable (JournalingSuggestion.Workout.Details) -> HealthKit.HKQuantity?, зависимости: ["HealthKit"], главныйАктор: true)
        добавить("JournalingSuggestions.JournalingSuggestion.WorkoutGroup.activeEnergyBurned(JournalingSuggestion.WorkoutGroup)", "HealthKit.HKQuantity?", "{ $0.activeEnergyBurned } as @MainActor @Sendable (JournalingSuggestion.WorkoutGroup) -> HealthKit.HKQuantity?", { $0.activeEnergyBurned } as @MainActor @Sendable (JournalingSuggestion.WorkoutGroup) -> HealthKit.HKQuantity?, зависимости: ["HealthKit"], главныйАктор: true)
        добавить("JournalingSuggestions.JournalingSuggestion.WorkoutGroup.averageHeartRate(JournalingSuggestion.WorkoutGroup)", "HealthKit.HKQuantity?", "{ $0.averageHeartRate } as @MainActor @Sendable (JournalingSuggestion.WorkoutGroup) -> HealthKit.HKQuantity?", { $0.averageHeartRate } as @MainActor @Sendable (JournalingSuggestion.WorkoutGroup) -> HealthKit.HKQuantity?, зависимости: ["HealthKit"], главныйАктор: true)
    }
}
