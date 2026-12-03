// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Network
import NetworkExtension

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б5a1328215dcf5621c5b06005_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("NetworkExtension.NENetworkRule.matchLocalNetworkEndpoint(NENetworkRule)", "Network.NWEndpoint?", "{ $0.matchLocalNetworkEndpoint } as @MainActor @Sendable (NENetworkRule) -> Network.NWEndpoint?", { $0.matchLocalNetworkEndpoint } as @MainActor @Sendable (NENetworkRule) -> Network.NWEndpoint?, зависимости: ["Network"], главныйАктор: true)
        добавить("NetworkExtension.NENetworkRule.matchRemoteHostOrNetworkEndpoint(NENetworkRule)", "Network.NWEndpoint?", "{ $0.matchRemoteHostOrNetworkEndpoint } as @MainActor @Sendable (NENetworkRule) -> Network.NWEndpoint?", { $0.matchRemoteHostOrNetworkEndpoint } as @MainActor @Sendable (NENetworkRule) -> Network.NWEndpoint?, зависимости: ["Network"], главныйАктор: true)
    }
}
#endif
