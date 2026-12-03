// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Network

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б42c7230e41914726605a5ac8_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Network.NWEthernetChannel.EthernetAddress.!=(NWEthernetChannel.EthernetAddress,NWEthernetChannel.EthernetAddress)", "Bool", "{ $0 != $1 } as @Sendable (NWEthernetChannel.EthernetAddress, NWEthernetChannel.EthernetAddress) -> Bool", { $0 != $1 } as @Sendable (NWEthernetChannel.EthernetAddress, NWEthernetChannel.EthernetAddress) -> Bool)
        добавить("Network.NWEthernetChannel.EthernetAddress.==(NWEthernetChannel.EthernetAddress,NWEthernetChannel.EthernetAddress)", "Bool", "{ $0 == $1 } as @Sendable (NWEthernetChannel.EthernetAddress, NWEthernetChannel.EthernetAddress) -> Bool", { $0 == $1 } as @Sendable (NWEthernetChannel.EthernetAddress, NWEthernetChannel.EthernetAddress) -> Bool)
        добавить("Network.NWEthernetChannel.EthernetAddress.debugDescription(NWEthernetChannel.EthernetAddress)", "String", "{ $0.debugDescription } as @Sendable (NWEthernetChannel.EthernetAddress) -> String", { $0.debugDescription } as @Sendable (NWEthernetChannel.EthernetAddress) -> String)
        добавить("Network.NWEthernetChannel.EthernetAddress.hashValue(NWEthernetChannel.EthernetAddress)", "Int", "{ $0.hashValue } as @Sendable (NWEthernetChannel.EthernetAddress) -> Int", { $0.hashValue } as @Sendable (NWEthernetChannel.EthernetAddress) -> Int)
        добавить("Network.NWEthernetChannel.EthernetAddress.init(Foundation.Data)", "NWEthernetChannel.EthernetAddress?", "{ NWEthernetChannel.EthernetAddress($0) } as @Sendable (Foundation.Data) -> NWEthernetChannel.EthernetAddress?", { NWEthernetChannel.EthernetAddress($0) } as @Sendable (Foundation.Data) -> NWEthernetChannel.EthernetAddress?)
        добавить("Network.NWEthernetChannel.EthernetAddress.init(String)", "NWEthernetChannel.EthernetAddress?", "{ NWEthernetChannel.EthernetAddress($0) } as @Sendable (String) -> NWEthernetChannel.EthernetAddress?", { NWEthernetChannel.EthernetAddress($0) } as @Sendable (String) -> NWEthernetChannel.EthernetAddress?)
        добавить("Network.NWEthernetChannel.EthernetAddress.rawValue(NWEthernetChannel.EthernetAddress)", "Foundation.Data", "{ $0.rawValue } as @Sendable (NWEthernetChannel.EthernetAddress) -> Foundation.Data", { $0.rawValue } as @Sendable (NWEthernetChannel.EthernetAddress) -> Foundation.Data)
        добавить("Network.NWEthernetChannel.State.!=(NWEthernetChannel.State,NWEthernetChannel.State)", "Bool", "{ $0 != $1 } as @Sendable (NWEthernetChannel.State, NWEthernetChannel.State) -> Bool", { $0 != $1 } as @Sendable (NWEthernetChannel.State, NWEthernetChannel.State) -> Bool)
        добавить("Network.NWEthernetChannel.State.==(NWEthernetChannel.State,NWEthernetChannel.State)", "Bool", "{ $0 == $1 } as @Sendable (NWEthernetChannel.State, NWEthernetChannel.State) -> Bool", { $0 == $1 } as @Sendable (NWEthernetChannel.State, NWEthernetChannel.State) -> Bool)
        добавить("Network.NWEthernetChannel.State.cancelled()", "NWEthernetChannel.State", "{ NWEthernetChannel.State.cancelled } as @Sendable () -> NWEthernetChannel.State", { NWEthernetChannel.State.cancelled } as @Sendable () -> NWEthernetChannel.State)
        добавить("Network.NWEthernetChannel.State.failed(NWError)", "NWEthernetChannel.State", "{ NWEthernetChannel.State.failed($0) } as @Sendable (NWError) -> NWEthernetChannel.State", { NWEthernetChannel.State.failed($0) } as @Sendable (NWError) -> NWEthernetChannel.State)
        добавить("Network.NWEthernetChannel.State.preparing()", "NWEthernetChannel.State", "{ NWEthernetChannel.State.preparing } as @Sendable () -> NWEthernetChannel.State", { NWEthernetChannel.State.preparing } as @Sendable () -> NWEthernetChannel.State)
        добавить("Network.NWEthernetChannel.State.ready()", "NWEthernetChannel.State", "{ NWEthernetChannel.State.ready } as @Sendable () -> NWEthernetChannel.State", { NWEthernetChannel.State.ready } as @Sendable () -> NWEthernetChannel.State)
        добавить("Network.NWEthernetChannel.State.setup()", "NWEthernetChannel.State", "{ NWEthernetChannel.State.setup } as @Sendable () -> NWEthernetChannel.State", { NWEthernetChannel.State.setup } as @Sendable () -> NWEthernetChannel.State)
        добавить("Network.NWEthernetChannel.State.waiting(NWError)", "NWEthernetChannel.State", "{ NWEthernetChannel.State.waiting($0) } as @Sendable (NWError) -> NWEthernetChannel.State", { NWEthernetChannel.State.waiting($0) } as @Sendable (NWError) -> NWEthernetChannel.State)
        добавить("Network.NWEthernetChannel.cancel(NWEthernetChannel)", "Void", "{ $0.cancel() } as @Sendable (NWEthernetChannel) -> Void", { $0.cancel() } as @Sendable (NWEthernetChannel) -> Void)
        добавить("Network.NWEthernetChannel.debugDescription(NWEthernetChannel)", "String", "{ $0.debugDescription } as @Sendable (NWEthernetChannel) -> String", { $0.debugDescription } as @Sendable (NWEthernetChannel) -> String)
        добавить("Network.NWEthernetChannel.etherType(NWEthernetChannel)", "UInt16", "{ $0.etherType } as @Sendable (NWEthernetChannel) -> UInt16", { $0.etherType } as @Sendable (NWEthernetChannel) -> UInt16)
        добавить("Network.NWEthernetChannel.init(on:NWInterface,etherType:UInt16)", "NWEthernetChannel", "{ NWEthernetChannel(on: $0, etherType: $1) } as @Sendable (NWInterface, UInt16) -> NWEthernetChannel", { NWEthernetChannel(on: $0, etherType: $1) } as @Sendable (NWInterface, UInt16) -> NWEthernetChannel)
        добавить("Network.NWEthernetChannel.init(on:NWInterface,etherType:UInt16,parameters:NWParameters)", "NWEthernetChannel", "{ NWEthernetChannel(on: $0, etherType: $1, parameters: $2) } as @Sendable (NWInterface, UInt16, NWParameters) -> NWEthernetChannel", { NWEthernetChannel(on: $0, etherType: $1, parameters: $2) } as @Sendable (NWInterface, UInt16, NWParameters) -> NWEthernetChannel)
        добавить("Network.NWEthernetChannel.interface(NWEthernetChannel)", "NWInterface", "{ $0.interface } as @Sendable (NWEthernetChannel) -> NWInterface", { $0.interface } as @Sendable (NWEthernetChannel) -> NWInterface)
        добавить("Network.NWEthernetChannel.maximumPayloadSize(NWEthernetChannel)", "Int", "{ $0.maximumPayloadSize } as @Sendable (NWEthernetChannel) -> Int", { $0.maximumPayloadSize } as @Sendable (NWEthernetChannel) -> Int)
        добавить("Network.NWEthernetChannel.state(NWEthernetChannel)", "NWEthernetChannel.State", "{ $0.state } as @Sendable (NWEthernetChannel) -> NWEthernetChannel.State", { $0.state } as @Sendable (NWEthernetChannel) -> NWEthernetChannel.State)
        добавить("Network.NWListener.init(launchdSocketKey:String,parameters:NWParameters)", "NWListener", "{ NWListener(launchdSocketKey: $0, parameters: $1) } as @Sendable (String, NWParameters) -> NWListener", { NWListener(launchdSocketKey: $0, parameters: $1) } as @Sendable (String, NWParameters) -> NWListener)
        добавить("Network.NWParameters.init(customIPProtocolNumber:UInt8)", "NWParameters", "{ NWParameters(customIPProtocolNumber: $0) } as @Sendable (UInt8) -> NWParameters", { NWParameters(customIPProtocolNumber: $0) } as @Sendable (UInt8) -> NWParameters)
        добавить("Network.NWPathMonitor.ethernetChannel()", "NWPathMonitor", "{ NWPathMonitor.ethernetChannel } as @Sendable () -> NWPathMonitor", { NWPathMonitor.ethernetChannel } as @Sendable () -> NWPathMonitor)
        добавить("Network.nw_ethernet_channel_state_cancelled() get", "nw_ethernet_channel_state_t", "{ Network.nw_ethernet_channel_state_cancelled } as @Sendable () -> nw_ethernet_channel_state_t", { Network.nw_ethernet_channel_state_cancelled } as @Sendable () -> nw_ethernet_channel_state_t)
        добавить("Network.nw_ethernet_channel_state_failed() get", "nw_ethernet_channel_state_t", "{ Network.nw_ethernet_channel_state_failed } as @Sendable () -> nw_ethernet_channel_state_t", { Network.nw_ethernet_channel_state_failed } as @Sendable () -> nw_ethernet_channel_state_t)
        добавить("Network.nw_ethernet_channel_state_invalid() get", "nw_ethernet_channel_state_t", "{ Network.nw_ethernet_channel_state_invalid } as @Sendable () -> nw_ethernet_channel_state_t", { Network.nw_ethernet_channel_state_invalid } as @Sendable () -> nw_ethernet_channel_state_t)
        добавить("Network.nw_ethernet_channel_state_preparing() get", "nw_ethernet_channel_state_t", "{ Network.nw_ethernet_channel_state_preparing } as @Sendable () -> nw_ethernet_channel_state_t", { Network.nw_ethernet_channel_state_preparing } as @Sendable () -> nw_ethernet_channel_state_t)
        добавить("Network.nw_ethernet_channel_state_ready() get", "nw_ethernet_channel_state_t", "{ Network.nw_ethernet_channel_state_ready } as @Sendable () -> nw_ethernet_channel_state_t", { Network.nw_ethernet_channel_state_ready } as @Sendable () -> nw_ethernet_channel_state_t)
        добавить("Network.nw_ethernet_channel_state_t.!=(nw_ethernet_channel_state_t,nw_ethernet_channel_state_t)", "Bool", "{ $0 != $1 } as @Sendable (nw_ethernet_channel_state_t, nw_ethernet_channel_state_t) -> Bool", { $0 != $1 } as @Sendable (nw_ethernet_channel_state_t, nw_ethernet_channel_state_t) -> Bool)
        добавить("Network.nw_ethernet_channel_state_t.hashValue(nw_ethernet_channel_state_t)", "Int", "{ $0.hashValue } as @Sendable (nw_ethernet_channel_state_t) -> Int", { $0.hashValue } as @Sendable (nw_ethernet_channel_state_t) -> Int)
        добавить("Network.nw_ethernet_channel_state_t.init(UInt32)", "nw_ethernet_channel_state_t", "{ nw_ethernet_channel_state_t($0) } as @Sendable (UInt32) -> nw_ethernet_channel_state_t", { nw_ethernet_channel_state_t($0) } as @Sendable (UInt32) -> nw_ethernet_channel_state_t)
        добавить("Network.nw_ethernet_channel_state_t.init(rawValue:UInt32)", "nw_ethernet_channel_state_t", "{ nw_ethernet_channel_state_t(rawValue: $0) } as @Sendable (UInt32) -> nw_ethernet_channel_state_t", { nw_ethernet_channel_state_t(rawValue: $0) } as @Sendable (UInt32) -> nw_ethernet_channel_state_t)
        добавить("Network.nw_ethernet_channel_state_t.rawValue(nw_ethernet_channel_state_t)", "UInt32", "{ $0.rawValue } as @Sendable (nw_ethernet_channel_state_t) -> UInt32", { $0.rawValue } as @Sendable (nw_ethernet_channel_state_t) -> UInt32)
        добавить("Network.nw_ethernet_channel_state_waiting() get", "nw_ethernet_channel_state_t", "{ Network.nw_ethernet_channel_state_waiting } as @Sendable () -> nw_ethernet_channel_state_t", { Network.nw_ethernet_channel_state_waiting } as @Sendable () -> nw_ethernet_channel_state_t)
    }
}
#endif
