// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import NetworkExtension

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыNetworkExtension() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("NetworkExtension.NEAppProxyFlowError.Code.rawValue(NEAppProxyFlowError.Code)", "Int", "{ $0.rawValue } as @Sendable (NEAppProxyFlowError.Code) -> Int", { $0.rawValue } as @Sendable (NEAppProxyFlowError.Code) -> Int)
        добавить("NetworkExtension.NEDNSProtocol.rawValue(NEDNSProtocol)", "Int", "{ $0.rawValue } as @Sendable (NEDNSProtocol) -> Int", { $0.rawValue } as @Sendable (NEDNSProtocol) -> Int)
        добавить("NetworkExtension.NEDNSProxyManagerError.rawValue(NEDNSProxyManagerError)", "Int", "{ $0.rawValue } as @Sendable (NEDNSProxyManagerError) -> Int", { $0.rawValue } as @Sendable (NEDNSProxyManagerError) -> Int)
        добавить("NetworkExtension.NEDNSSettingsManagerError.rawValue(NEDNSSettingsManagerError)", "Int", "{ $0.rawValue } as @Sendable (NEDNSSettingsManagerError) -> Int", { $0.rawValue } as @Sendable (NEDNSSettingsManagerError) -> Int)
        добавить("NetworkExtension.NEEvaluateConnectionRuleAction.rawValue(NEEvaluateConnectionRuleAction)", "Int", "{ $0.rawValue } as @Sendable (NEEvaluateConnectionRuleAction) -> Int", { $0.rawValue } as @Sendable (NEEvaluateConnectionRuleAction) -> Int)
        добавить("NetworkExtension.NEFilterAction.rawValue(NEFilterAction)", "Int", "{ $0.rawValue } as @Sendable (NEFilterAction) -> Int", { $0.rawValue } as @Sendable (NEFilterAction) -> Int)
        добавить("NetworkExtension.NEFilterDataAttribute.rawValue(NEFilterDataAttribute)", "Int", "{ $0.rawValue } as @Sendable (NEFilterDataAttribute) -> Int", { $0.rawValue } as @Sendable (NEFilterDataAttribute) -> Int)
        добавить("NetworkExtension.NEFilterManager.Grade.rawValue(NEFilterManager.Grade)", "Int", "{ $0.rawValue } as @Sendable (NEFilterManager.Grade) -> Int", { $0.rawValue } as @Sendable (NEFilterManager.Grade) -> Int)
        добавить("NetworkExtension.NEFilterManagerError.rawValue(NEFilterManagerError)", "Int", "{ $0.rawValue } as @Sendable (NEFilterManagerError) -> Int", { $0.rawValue } as @Sendable (NEFilterManagerError) -> Int)
        добавить("NetworkExtension.NEFilterPacketProvider.Verdict.rawValue(NEFilterPacketProvider.Verdict)", "Int", "{ $0.rawValue } as @Sendable (NEFilterPacketProvider.Verdict) -> Int", { $0.rawValue } as @Sendable (NEFilterPacketProvider.Verdict) -> Int)
        добавить("NetworkExtension.NEFilterReport.Event.rawValue(NEFilterReport.Event)", "Int", "{ $0.rawValue } as @Sendable (NEFilterReport.Event) -> Int", { $0.rawValue } as @Sendable (NEFilterReport.Event) -> Int)
        добавить("NetworkExtension.NEFilterReport.Frequency.rawValue(NEFilterReport.Frequency)", "Int", "{ $0.rawValue } as @Sendable (NEFilterReport.Frequency) -> Int", { $0.rawValue } as @Sendable (NEFilterReport.Frequency) -> Int)
        добавить("NetworkExtension.NEOnDemandRuleAction.rawValue(NEOnDemandRuleAction)", "Int", "{ $0.rawValue } as @Sendable (NEOnDemandRuleAction) -> Int", { $0.rawValue } as @Sendable (NEOnDemandRuleAction) -> Int)
        добавить("NetworkExtension.NEOnDemandRuleInterfaceType.rawValue(NEOnDemandRuleInterfaceType)", "Int", "{ $0.rawValue } as @Sendable (NEOnDemandRuleInterfaceType) -> Int", { $0.rawValue } as @Sendable (NEOnDemandRuleInterfaceType) -> Int)
        добавить("NetworkExtension.NEProviderStopReason.rawValue(NEProviderStopReason)", "Int", "{ $0.rawValue } as @Sendable (NEProviderStopReason) -> Int", { $0.rawValue } as @Sendable (NEProviderStopReason) -> Int)
        добавить("NetworkExtension.NERelayManagerClientError.rawValue(NERelayManagerClientError)", "Int", "{ $0.rawValue } as @Sendable (NERelayManagerClientError) -> Int", { $0.rawValue } as @Sendable (NERelayManagerClientError) -> Int)
        добавить("NetworkExtension.NERelayManagerError.rawValue(NERelayManagerError)", "Int", "{ $0.rawValue } as @Sendable (NERelayManagerError) -> Int", { $0.rawValue } as @Sendable (NERelayManagerError) -> Int)
        добавить("NetworkExtension.NETrafficDirection.rawValue(NETrafficDirection)", "Int", "{ $0.rawValue } as @Sendable (NETrafficDirection) -> Int", { $0.rawValue } as @Sendable (NETrafficDirection) -> Int)
        добавить("NetworkExtension.NETunnelProviderError.Code.rawValue(NETunnelProviderError.Code)", "Int", "{ $0.rawValue } as @Sendable (NETunnelProviderError.Code) -> Int", { $0.rawValue } as @Sendable (NETunnelProviderError.Code) -> Int)
        добавить("NetworkExtension.NETunnelProviderRoutingMethod.rawValue(NETunnelProviderRoutingMethod)", "Int", "{ $0.rawValue } as @Sendable (NETunnelProviderRoutingMethod) -> Int", { $0.rawValue } as @Sendable (NETunnelProviderRoutingMethod) -> Int)
        добавить("NetworkExtension.NEURLFilter.Verdict.rawValue(NEURLFilter.Verdict)", "Int", "{ $0.rawValue } as @Sendable (NEURLFilter.Verdict) -> Int", { $0.rawValue } as @Sendable (NEURLFilter.Verdict) -> Int)
        добавить("NetworkExtension.NEVPNConnectionError.rawValue(NEVPNConnectionError)", "Int", "{ $0.rawValue } as @Sendable (NEVPNConnectionError) -> Int", { $0.rawValue } as @Sendable (NEVPNConnectionError) -> Int)
        добавить("NetworkExtension.NEVPNError.Code.rawValue(NEVPNError.Code)", "Int", "{ $0.rawValue } as @Sendable (NEVPNError.Code) -> Int", { $0.rawValue } as @Sendable (NEVPNError.Code) -> Int)
        добавить("NetworkExtension.NEVPNIKEAuthenticationMethod.rawValue(NEVPNIKEAuthenticationMethod)", "Int", "{ $0.rawValue } as @Sendable (NEVPNIKEAuthenticationMethod) -> Int", { $0.rawValue } as @Sendable (NEVPNIKEAuthenticationMethod) -> Int)
        добавить("NetworkExtension.NEVPNIKEv2CertificateType.rawValue(NEVPNIKEv2CertificateType)", "Int", "{ $0.rawValue } as @Sendable (NEVPNIKEv2CertificateType) -> Int", { $0.rawValue } as @Sendable (NEVPNIKEv2CertificateType) -> Int)
        добавить("NetworkExtension.NEVPNIKEv2DeadPeerDetectionRate.rawValue(NEVPNIKEv2DeadPeerDetectionRate)", "Int", "{ $0.rawValue } as @Sendable (NEVPNIKEv2DeadPeerDetectionRate) -> Int", { $0.rawValue } as @Sendable (NEVPNIKEv2DeadPeerDetectionRate) -> Int)
        добавить("NetworkExtension.NEVPNIKEv2DiffieHellmanGroup.rawValue(NEVPNIKEv2DiffieHellmanGroup)", "Int", "{ $0.rawValue } as @Sendable (NEVPNIKEv2DiffieHellmanGroup) -> Int", { $0.rawValue } as @Sendable (NEVPNIKEv2DiffieHellmanGroup) -> Int)
        добавить("NetworkExtension.NEVPNIKEv2EncryptionAlgorithm.rawValue(NEVPNIKEv2EncryptionAlgorithm)", "Int", "{ $0.rawValue } as @Sendable (NEVPNIKEv2EncryptionAlgorithm) -> Int", { $0.rawValue } as @Sendable (NEVPNIKEv2EncryptionAlgorithm) -> Int)
        добавить("NetworkExtension.NEVPNIKEv2IntegrityAlgorithm.rawValue(NEVPNIKEv2IntegrityAlgorithm)", "Int", "{ $0.rawValue } as @Sendable (NEVPNIKEv2IntegrityAlgorithm) -> Int", { $0.rawValue } as @Sendable (NEVPNIKEv2IntegrityAlgorithm) -> Int)
        добавить("NetworkExtension.NEVPNIKEv2PostQuantumKeyExchangeMethod.rawValue(NEVPNIKEv2PostQuantumKeyExchangeMethod)", "Int", "{ $0.rawValue } as @Sendable (NEVPNIKEv2PostQuantumKeyExchangeMethod) -> Int", { $0.rawValue } as @Sendable (NEVPNIKEv2PostQuantumKeyExchangeMethod) -> Int)
        добавить("NetworkExtension.NEVPNIKEv2TLSVersion.rawValue(NEVPNIKEv2TLSVersion)", "Int", "{ $0.rawValue } as @Sendable (NEVPNIKEv2TLSVersion) -> Int", { $0.rawValue } as @Sendable (NEVPNIKEv2TLSVersion) -> Int)
        добавить("NetworkExtension.NEVPNStatus.rawValue(NEVPNStatus)", "Int", "{ $0.rawValue } as @Sendable (NEVPNStatus) -> Int", { $0.rawValue } as @Sendable (NEVPNStatus) -> Int)
    }
}
#endif
