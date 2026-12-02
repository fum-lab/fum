// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ImmersiveMediaSupport
import Network

extension КаталогAPI {
    mutating func модуль447() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewReceiver.start(ImmersiveMediaRemotePreviewReceiver,Network.NWConnection) async throws", "Void", "{ try await $0.start(connection: $1) } as @Sendable (ImmersiveMediaRemotePreviewReceiver, Network.NWConnection) async throws -> Void", { try await $0.start(connection: $1) } as @Sendable (ImmersiveMediaRemotePreviewReceiver, Network.NWConnection) async throws -> Void, зависимости: ["Network"])
        добавитьОжидание("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewSender.connectReceiver(ImmersiveMediaRemotePreviewSender,String,Network.NWEndpoint) async throws", "Void", "{ try await $0.connectReceiver(name: $1, endpoint: $2) } as @Sendable (ImmersiveMediaRemotePreviewSender, String, Network.NWEndpoint) async throws -> Void", { try await $0.connectReceiver(name: $1, endpoint: $2) } as @Sendable (ImmersiveMediaRemotePreviewSender, String, Network.NWEndpoint) async throws -> Void, зависимости: ["Network"])
        добавитьОжидание("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewSender.init(networkParameters:Network.NWParameters?) async throws", "ImmersiveMediaRemotePreviewSender", "{ try await ImmersiveMediaRemotePreviewSender(networkParameters: $0) } as @Sendable (Network.NWParameters?) async throws -> ImmersiveMediaRemotePreviewSender", { try await ImmersiveMediaRemotePreviewSender(networkParameters: $0) } as @Sendable (Network.NWParameters?) async throws -> ImmersiveMediaRemotePreviewSender, зависимости: ["Network"])
    }
}
