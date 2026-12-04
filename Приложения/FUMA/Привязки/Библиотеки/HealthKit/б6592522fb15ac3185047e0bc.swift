// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import HealthKit

extension КаталогAPI {
    mutating func б6592522fb15ac3185047e0bc() {
        часть0()
    }

    private mutating func часть0() {
        добавить("HealthKit.HKQuantity.is(HKQuantity,HKUnit)", "Bool", "{ $0.is(compatibleWith: $1) } as @Sendable (HKQuantity, HKUnit) -> Bool", { $0.is(compatibleWith: $1) } as @Sendable (HKQuantity, HKUnit) -> Bool)
        добавить("HealthKit.HKQuantityType.is(HKQuantityType,HKUnit)", "Bool", "{ $0.is(compatibleWith: $1) } as @Sendable (HKQuantityType, HKUnit) -> Bool", { $0.is(compatibleWith: $1) } as @Sendable (HKQuantityType, HKUnit) -> Bool)
        добавить("HealthKit.HKSource.default()", "HKSource", "{ HKSource.default() } as @Sendable () -> HKSource", { HKSource.default() } as @Sendable () -> HKSource)
        добавитьОжидание("HealthKit.HKWorkoutSession.sendToRemoteWorkoutSession(HKWorkoutSession,Foundation.Data) async throws", "Void", "{ try await $0.sendToRemoteWorkoutSession(data: $1) } as @Sendable (HKWorkoutSession, Foundation.Data) async throws -> Void", { try await $0.sendToRemoteWorkoutSession(data: $1) } as @Sendable (HKWorkoutSession, Foundation.Data) async throws -> Void)
    }
}
