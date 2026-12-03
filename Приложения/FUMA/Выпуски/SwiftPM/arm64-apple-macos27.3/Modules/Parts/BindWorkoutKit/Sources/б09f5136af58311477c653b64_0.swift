// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import WorkoutKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б09f5136af58311477c653b64_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("WorkoutKit.WorkoutPlan.openInWorkoutApp(WorkoutPlan) async throws", "Void", "{ try await $0.openInWorkoutApp() } as @Sendable (WorkoutPlan) async throws -> Void", { try await $0.openInWorkoutApp() } as @Sendable (WorkoutPlan) async throws -> Void)
    }
}
#endif
