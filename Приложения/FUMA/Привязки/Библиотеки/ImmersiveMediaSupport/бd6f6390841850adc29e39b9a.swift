// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ImmersiveMediaSupport
import Network

extension КаталогAPI {
    mutating func бd6f6390841850adc29e39b9a() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewReceiver.start(ImmersiveMediaRemotePreviewReceiver,Network.NWConnection) async throws", "Void", "{ try await $0.start(connection: $1) } as @Sendable (ImmersiveMediaRemotePreviewReceiver, Network.NWConnection) async throws -> Void", { try await $0.start(connection: $1) } as @Sendable (ImmersiveMediaRemotePreviewReceiver, Network.NWConnection) async throws -> Void, зависимости: ["Network"])
    }
}
