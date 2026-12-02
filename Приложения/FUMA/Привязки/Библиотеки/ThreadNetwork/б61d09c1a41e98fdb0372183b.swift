// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ThreadNetwork

extension КаталогAPI {
    mutating func б61d09c1a41e98fdb0372183b() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("ThreadNetwork.THClient.activeCredentialsForNearbyNetworks(THClient) async throws", "Set<THCredentials>", "{ try await $0.activeCredentialsForNearbyNetworks } as @MainActor @Sendable (THClient) async throws -> Set<THCredentials>", { try await $0.activeCredentialsForNearbyNetworks } as @MainActor @Sendable (THClient) async throws -> Set<THCredentials>, главныйАктор: true)
    }
}
