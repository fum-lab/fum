// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import NetworkExtension
import ObjectiveC

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бaff2477f25b7c6defa103b86_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("NetworkExtension.NEPacketTunnelProvider.startTunnel(NEPacketTunnelProvider,[String : ObjectiveC.NSObject]?) async throws", "Void", "{ try await $0.startTunnel(options: $1) } as @MainActor @Sendable (NEPacketTunnelProvider, [String : ObjectiveC.NSObject]?) async throws -> Void", { try await $0.startTunnel(options: $1) } as @MainActor @Sendable (NEPacketTunnelProvider, [String : ObjectiveC.NSObject]?) async throws -> Void, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("NetworkExtension.NEVPNConnection.startVPNTunnel(NEVPNConnection,[String : ObjectiveC.NSObject]?) throws", "Void", "{ try $0.startVPNTunnel(options: $1) } as @MainActor @Sendable (NEVPNConnection, [String : ObjectiveC.NSObject]?) throws -> Void", { try $0.startVPNTunnel(options: $1) } as @MainActor @Sendable (NEVPNConnection, [String : ObjectiveC.NSObject]?) throws -> Void, зависимости: ["ObjectiveC"], главныйАктор: true)
    }
}
#endif
