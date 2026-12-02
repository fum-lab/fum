// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Network
import NetworkExtension

extension КаталогAPI {
    mutating func модуль551() {
        часть0()
    }

    private mutating func часть0() {
        добавить("NetworkExtension.NEAppProxyFlow.interface(NEAppProxyFlow)", "Network.NWInterface?", "{ $0.interface } as @MainActor @Sendable (NEAppProxyFlow) -> Network.NWInterface?", { $0.interface } as @MainActor @Sendable (NEAppProxyFlow) -> Network.NWInterface?, зависимости: ["Network"], главныйАктор: true)
        добавитьИзменение("NetworkExtension.NEAppProxyFlow.interface(NEAppProxyFlow,Network.NWInterface?) set", "Void", "{ $0.interface = $1 } as @MainActor @Sendable (inout NEAppProxyFlow, Network.NWInterface?) -> Void", { $0.interface = $1 } as @MainActor @Sendable (inout NEAppProxyFlow, Network.NWInterface?) -> Void, зависимости: ["Network"], главныйАктор: true)
        добавить("NetworkExtension.NEAppProxyFlow.setMetadata(NEAppProxyFlow,Network.NWParameters)", "Void", "{ $0.setMetadata(on: $1) } as @MainActor @Sendable (NEAppProxyFlow, Network.NWParameters) -> Void", { $0.setMetadata(on: $1) } as @MainActor @Sendable (NEAppProxyFlow, Network.NWParameters) -> Void, зависимости: ["Network"], главныйАктор: true)
        добавить("NetworkExtension.NEAppProxyTCPFlow.remoteFlowEndpoint(NEAppProxyTCPFlow)", "Network.NWEndpoint", "{ $0.remoteFlowEndpoint } as @MainActor @Sendable (NEAppProxyTCPFlow) -> Network.NWEndpoint", { $0.remoteFlowEndpoint } as @MainActor @Sendable (NEAppProxyTCPFlow) -> Network.NWEndpoint, зависимости: ["Network"], главныйАктор: true)
        добавить("NetworkExtension.NEAppProxyUDPFlow.localFlowEndpoint(NEAppProxyUDPFlow)", "Network.NWEndpoint?", "{ $0.localFlowEndpoint } as @MainActor @Sendable (NEAppProxyUDPFlow) -> Network.NWEndpoint?", { $0.localFlowEndpoint } as @MainActor @Sendable (NEAppProxyUDPFlow) -> Network.NWEndpoint?, зависимости: ["Network"], главныйАктор: true)
        добавить("NetworkExtension.NEFilterSocketFlow.localFlowEndpoint(NEFilterSocketFlow)", "Network.NWEndpoint?", "{ $0.localFlowEndpoint } as @MainActor @Sendable (NEFilterSocketFlow) -> Network.NWEndpoint?", { $0.localFlowEndpoint } as @MainActor @Sendable (NEFilterSocketFlow) -> Network.NWEndpoint?, зависимости: ["Network"], главныйАктор: true)
        добавить("NetworkExtension.NEFilterSocketFlow.remoteFlowEndpoint(NEFilterSocketFlow)", "Network.NWEndpoint?", "{ $0.remoteFlowEndpoint } as @MainActor @Sendable (NEFilterSocketFlow) -> Network.NWEndpoint?", { $0.remoteFlowEndpoint } as @MainActor @Sendable (NEFilterSocketFlow) -> Network.NWEndpoint?, зависимости: ["Network"], главныйАктор: true)
        добавить("NetworkExtension.NENetworkRule.matchLocalNetworkEndpoint(NENetworkRule)", "Network.NWEndpoint?", "{ $0.matchLocalNetworkEndpoint } as @MainActor @Sendable (NENetworkRule) -> Network.NWEndpoint?", { $0.matchLocalNetworkEndpoint } as @MainActor @Sendable (NENetworkRule) -> Network.NWEndpoint?, зависимости: ["Network"], главныйАктор: true)
        добавить("NetworkExtension.NENetworkRule.matchRemoteHostOrNetworkEndpoint(NENetworkRule)", "Network.NWEndpoint?", "{ $0.matchRemoteHostOrNetworkEndpoint } as @MainActor @Sendable (NENetworkRule) -> Network.NWEndpoint?", { $0.matchRemoteHostOrNetworkEndpoint } as @MainActor @Sendable (NENetworkRule) -> Network.NWEndpoint?, зависимости: ["Network"], главныйАктор: true)
        добавить("NetworkExtension.NEPacketTunnelProvider.virtualInterface(NEPacketTunnelProvider)", "Network.NWInterface?", "{ $0.virtualInterface } as @MainActor @Sendable (NEPacketTunnelProvider) -> Network.NWInterface?", { $0.virtualInterface } as @MainActor @Sendable (NEPacketTunnelProvider) -> Network.NWInterface?, зависимости: ["Network"], главныйАктор: true)
    }
}
