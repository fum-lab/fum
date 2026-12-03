// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ImmersiveMediaSupport
import Network

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd6f6390841850adc29e39b9a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewReceiver.start(ImmersiveMediaRemotePreviewReceiver,Network.NWConnection) async throws", "Void", "{ try await $0.start(connection: $1) } as @Sendable (ImmersiveMediaRemotePreviewReceiver, Network.NWConnection) async throws -> Void", { try await $0.start(connection: $1) } as @Sendable (ImmersiveMediaRemotePreviewReceiver, Network.NWConnection) async throws -> Void, зависимости: ["Network"])
    }
}
#endif
