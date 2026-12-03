// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ThreadNetwork

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б61d09c1a41e98fdb0372183b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("ThreadNetwork.THClient.activeCredentialsForNearbyNetworks(THClient) async throws", "Set<THCredentials>", "{ try await $0.activeCredentialsForNearbyNetworks } as @MainActor @Sendable (THClient) async throws -> Set<THCredentials>", { try await $0.activeCredentialsForNearbyNetworks } as @MainActor @Sendable (THClient) async throws -> Set<THCredentials>, главныйАктор: true)
    }
}
#endif
