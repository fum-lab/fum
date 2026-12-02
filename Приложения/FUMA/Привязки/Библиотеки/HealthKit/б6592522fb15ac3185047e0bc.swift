// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import HealthKit

extension КаталогAPI {
    mutating func б6592522fb15ac3185047e0bc() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("HealthKit.HKWorkoutSession.sendToRemoteWorkoutSession(HKWorkoutSession,Foundation.Data) async throws", "Void", "{ try await $0.sendToRemoteWorkoutSession(data: $1) } as @Sendable (HKWorkoutSession, Foundation.Data) async throws -> Void", { try await $0.sendToRemoteWorkoutSession(data: $1) } as @Sendable (HKWorkoutSession, Foundation.Data) async throws -> Void)
    }
}
