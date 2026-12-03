// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ImmersiveMediaSupport

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б83e9a092626013e2dd55006d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewSender.connectedReceiverNames(ImmersiveMediaRemotePreviewSender)", "[String]", "{ $0.connectedReceiverNames } as @Sendable (ImmersiveMediaRemotePreviewSender) -> [String]", { $0.connectedReceiverNames } as @Sendable (ImmersiveMediaRemotePreviewSender) -> [String])
        добавитьОжидание("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewSender.disconnectReceiver(ImmersiveMediaRemotePreviewSender,String) async", "Void", "{ await $0.disconnectReceiver(name: $1) } as @Sendable (ImmersiveMediaRemotePreviewSender, String) async -> Void", { await $0.disconnectReceiver(name: $1) } as @Sendable (ImmersiveMediaRemotePreviewSender, String) async -> Void)
        добавить("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewSender.isReadyToSendData(ImmersiveMediaRemotePreviewSender)", "Bool", "{ $0.isReadyToSendData } as @Sendable (ImmersiveMediaRemotePreviewSender) -> Bool", { $0.isReadyToSendData } as @Sendable (ImmersiveMediaRemotePreviewSender) -> Bool)
        добавить("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewSender.preferredFrameRate(ImmersiveMediaRemotePreviewSender)", "Int", "{ $0.preferredFrameRate } as @Sendable (ImmersiveMediaRemotePreviewSender) -> Int", { $0.preferredFrameRate } as @Sendable (ImmersiveMediaRemotePreviewSender) -> Int)
        добавитьИзменение("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewSender.preferredFrameRate(ImmersiveMediaRemotePreviewSender,Int) set", "Void", "{ $0.preferredFrameRate = $1 } as @Sendable (inout ImmersiveMediaRemotePreviewSender, Int) -> Void", { $0.preferredFrameRate = $1 } as @Sendable (inout ImmersiveMediaRemotePreviewSender, Int) -> Void)
        добавить("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewSender.preferredVideoHeight(ImmersiveMediaRemotePreviewSender)", "Int", "{ $0.preferredVideoHeight } as @Sendable (ImmersiveMediaRemotePreviewSender) -> Int", { $0.preferredVideoHeight } as @Sendable (ImmersiveMediaRemotePreviewSender) -> Int)
        добавитьИзменение("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewSender.preferredVideoHeight(ImmersiveMediaRemotePreviewSender,Int) set", "Void", "{ $0.preferredVideoHeight = $1 } as @Sendable (inout ImmersiveMediaRemotePreviewSender, Int) -> Void", { $0.preferredVideoHeight = $1 } as @Sendable (inout ImmersiveMediaRemotePreviewSender, Int) -> Void)
        добавить("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewSender.preferredVideoWidth(ImmersiveMediaRemotePreviewSender)", "Int", "{ $0.preferredVideoWidth } as @Sendable (ImmersiveMediaRemotePreviewSender) -> Int", { $0.preferredVideoWidth } as @Sendable (ImmersiveMediaRemotePreviewSender) -> Int)
        добавитьИзменение("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewSender.preferredVideoWidth(ImmersiveMediaRemotePreviewSender,Int) set", "Void", "{ $0.preferredVideoWidth = $1 } as @Sendable (inout ImmersiveMediaRemotePreviewSender, Int) -> Void", { $0.preferredVideoWidth = $1 } as @Sendable (inout ImmersiveMediaRemotePreviewSender, Int) -> Void)
        добавитьОжидание("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewSender.send(ImmersiveMediaRemotePreviewSender,VenueDescriptor) async throws", "Void", "{ try await $0.send(venueDescriptor: $1) } as @Sendable (ImmersiveMediaRemotePreviewSender, VenueDescriptor) async throws -> Void", { try await $0.send(venueDescriptor: $1) } as @Sendable (ImmersiveMediaRemotePreviewSender, VenueDescriptor) async throws -> Void)
        добавитьОжидание("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewSender.sendVenueDescriptor(ImmersiveMediaRemotePreviewSender,Foundation.URL) async throws", "Void", "{ try await $0.sendVenueDescriptor(at: $1) } as @Sendable (ImmersiveMediaRemotePreviewSender, Foundation.URL) async throws -> Void", { try await $0.sendVenueDescriptor(at: $1) } as @Sendable (ImmersiveMediaRemotePreviewSender, Foundation.URL) async throws -> Void)
        добавитьОжидание("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewSender.start(ImmersiveMediaRemotePreviewSender) async", "Void", "{ await $0.start() } as @Sendable (ImmersiveMediaRemotePreviewSender) async -> Void", { await $0.start() } as @Sendable (ImmersiveMediaRemotePreviewSender) async -> Void)
        добавитьОжидание("ImmersiveMediaSupport.ImmersiveMediaRemotePreviewSender.stop(ImmersiveMediaRemotePreviewSender) async", "Void", "{ await $0.stop() } as @Sendable (ImmersiveMediaRemotePreviewSender) async -> Void", { await $0.stop() } as @Sendable (ImmersiveMediaRemotePreviewSender) async -> Void)
    }
}
#endif
