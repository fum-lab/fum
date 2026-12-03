// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Network
import NetworkExtension

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6a680fb97d7e3b980d7f9aac_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("NetworkExtension.NEPacketTunnelProvider.virtualInterface(NEPacketTunnelProvider)", "Network.NWInterface?", "{ $0.virtualInterface } as @MainActor @Sendable (NEPacketTunnelProvider) -> Network.NWInterface?", { $0.virtualInterface } as @MainActor @Sendable (NEPacketTunnelProvider) -> Network.NWInterface?, зависимости: ["Network"], главныйАктор: true)
    }
}
#endif
