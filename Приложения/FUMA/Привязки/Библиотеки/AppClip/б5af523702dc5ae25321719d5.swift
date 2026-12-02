// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppClip
import CoreLocation
import Foundation

extension КаталогAPI {
    mutating func б5af523702dc5ae25321719d5() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("AppClip.APActivationPayload.confirmAcquired(APActivationPayload,CoreLocation.CLRegion) async throws", "Bool", "{ try await $0.confirmAcquired(in: $1) } as @MainActor @Sendable (APActivationPayload, CoreLocation.CLRegion) async throws -> Bool", { try await $0.confirmAcquired(in: $1) } as @MainActor @Sendable (APActivationPayload, CoreLocation.CLRegion) async throws -> Bool, зависимости: ["CoreLocation"], главныйАктор: true)
    }
}
