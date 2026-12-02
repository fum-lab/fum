// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import HealthKit

extension КаталогAPI {
    mutating func б35e0f5de96f5f3333067923f() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("HealthKit.HKHealthStore.recoverActiveWorkoutSession(HKHealthStore) async throws", "HKWorkoutSession?", "{ try await $0.recoverActiveWorkoutSession() } as @Sendable (HKHealthStore) async throws -> HKWorkoutSession?", { try await $0.recoverActiveWorkoutSession() } as @Sendable (HKHealthStore) async throws -> HKWorkoutSession?)
        добавить("HealthKit.HKLiveWorkoutZoneUpdate.currentZoneDuration(HKLiveWorkoutZoneUpdate)", "HKWorkoutZoneDuration?", "{ $0.currentZoneDuration } as @Sendable (HKLiveWorkoutZoneUpdate) -> HKWorkoutZoneDuration?", { $0.currentZoneDuration } as @Sendable (HKLiveWorkoutZoneUpdate) -> HKWorkoutZoneDuration?)
        добавить("HealthKit.HKLiveWorkoutZoneUpdate.previousZoneDuration(HKLiveWorkoutZoneUpdate)", "HKWorkoutZoneDuration?", "{ $0.previousZoneDuration } as @Sendable (HKLiveWorkoutZoneUpdate) -> HKWorkoutZoneDuration?", { $0.previousZoneDuration } as @Sendable (HKLiveWorkoutZoneUpdate) -> HKWorkoutZoneDuration?)
        добавить("HealthKit.HKLiveWorkoutZoneUpdate.zoneGroup(HKLiveWorkoutZoneUpdate)", "HKWorkoutZoneGroup?", "{ $0.zoneGroup } as @Sendable (HKLiveWorkoutZoneUpdate) -> HKWorkoutZoneGroup?", { $0.zoneGroup } as @Sendable (HKLiveWorkoutZoneUpdate) -> HKWorkoutZoneGroup?)
        добавить("HealthKit.HKWorkoutSession.associatedWorkoutBuilder(HKWorkoutSession)", "HKLiveWorkoutBuilder", "{ $0.associatedWorkoutBuilder() } as @Sendable (HKWorkoutSession) -> HKLiveWorkoutBuilder", { $0.associatedWorkoutBuilder() } as @Sendable (HKWorkoutSession) -> HKLiveWorkoutBuilder)
        добавить("HealthKit.HKWorkoutSession.init(healthStore:HKHealthStore,configuration:HKWorkoutConfiguration) throws", "HKWorkoutSession", "{ try HKWorkoutSession(healthStore: $0, configuration: $1) } as @MainActor @Sendable (HKHealthStore, HKWorkoutConfiguration) throws -> HKWorkoutSession", { try HKWorkoutSession(healthStore: $0, configuration: $1) } as @MainActor @Sendable (HKHealthStore, HKWorkoutConfiguration) throws -> HKWorkoutSession, главныйАктор: true)
    }
}
