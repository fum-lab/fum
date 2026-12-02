// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ImmersiveMediaSupport
import Network

extension КаталогAPI {
    mutating func б5ba8cf52bcaa79aead08207b() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewSender.connectReceiver(ImmersiveMediaRemotePreviewSender,String,Network.NWEndpoint) async throws", "Void", "{ try await $0.connectReceiver(name: $1, endpoint: $2) } as @Sendable (ImmersiveMediaRemotePreviewSender, String, Network.NWEndpoint) async throws -> Void", { try await $0.connectReceiver(name: $1, endpoint: $2) } as @Sendable (ImmersiveMediaRemotePreviewSender, String, Network.NWEndpoint) async throws -> Void, зависимости: ["Network"])
        добавитьОжидание("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewSender.init(networkParameters:Network.NWParameters?) async throws", "ImmersiveMediaRemotePreviewSender", "{ try await ImmersiveMediaRemotePreviewSender(networkParameters: $0) } as @Sendable (Network.NWParameters?) async throws -> ImmersiveMediaRemotePreviewSender", { try await ImmersiveMediaRemotePreviewSender(networkParameters: $0) } as @Sendable (Network.NWParameters?) async throws -> ImmersiveMediaRemotePreviewSender, зависимости: ["Network"])
    }
}
