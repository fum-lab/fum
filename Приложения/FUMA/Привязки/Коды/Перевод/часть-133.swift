// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import Network
@MainActor func часть13680(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.IPv6Address.Scope.global()", { IPv6Address.Scope.global } as @MainActor @Sendable () -> IPv6Address.Scope)
    } else {
        try обработать("Network.IPv6Address.Scope.global()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.IPv6Address.Scope.rawValue(IPv6Address.Scope)", { $0.rawValue } as @MainActor @Sendable (IPv6Address.Scope) -> UInt8)
    } else {
        try обработать("Network.IPv6Address.Scope.rawValue(IPv6Address.Scope)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13683(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.IPv6Address.Scope.init(rawValue:UInt8)", { IPv6Address.Scope(rawValue: $0) } as @MainActor @Sendable (UInt8) -> IPv6Address.Scope?)
    } else {
        try обработать("Network.IPv6Address.Scope.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.IPv6Address.Scope.rawValue(IPv6Address.Scope)", { $0.rawValue } as @MainActor @Sendable (IPv6Address.Scope) -> UInt8)
    } else {
        try обработать("Network.IPv6Address.Scope.rawValue(IPv6Address.Scope)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13686(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.NWBrowser.Result.Change.Flags.identical()", { NWBrowser.Result.Change.Flags.identical } as @Sendable () -> NWBrowser.Result.Change.Flags)
    } else {
        try обработать("Network.NWBrowser.Result.Change.Flags.identical()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.NWBrowser.Result.Change.Flags.rawValue(NWBrowser.Result.Change.Flags)", { $0.rawValue } as @Sendable (NWBrowser.Result.Change.Flags) -> UInt8)
    } else {
        try обработать("Network.NWBrowser.Result.Change.Flags.rawValue(NWBrowser.Result.Change.Flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13689(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.NWBrowser.Result.Change.Flags.init(rawValue:UInt8)", { NWBrowser.Result.Change.Flags(rawValue: $0) } as @Sendable (UInt8) -> NWBrowser.Result.Change.Flags)
    } else {
        try обработать("Network.NWBrowser.Result.Change.Flags.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.NWBrowser.Result.Change.Flags.rawValue(NWBrowser.Result.Change.Flags)", { $0.rawValue } as @Sendable (NWBrowser.Result.Change.Flags) -> UInt8)
    } else {
        try обработать("Network.NWBrowser.Result.Change.Flags.rawValue(NWBrowser.Result.Change.Flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13692(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.NWEndpoint.Port.any()", { NWEndpoint.Port.any } as @Sendable () -> NWEndpoint.Port)
    } else {
        try обработать("Network.NWEndpoint.Port.any()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.NWEndpoint.Port.rawValue(NWEndpoint.Port)", { $0.rawValue } as @Sendable (NWEndpoint.Port) -> UInt16)
    } else {
        try обработать("Network.NWEndpoint.Port.rawValue(NWEndpoint.Port)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13695(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.NWEndpoint.Port.init(rawValue:UInt16)", { NWEndpoint.Port(rawValue: $0) } as @Sendable (UInt16) -> NWEndpoint.Port?)
    } else {
        try обработать("Network.NWEndpoint.Port.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.NWEndpoint.Port.rawValue(NWEndpoint.Port)", { $0.rawValue } as @Sendable (NWEndpoint.Port) -> UInt16)
    } else {
        try обработать("Network.NWEndpoint.Port.rawValue(NWEndpoint.Port)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13698(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.NWProtocolWebSocket.CloseCode.Defined.abnormalClosure()", { NWProtocolWebSocket.CloseCode.Defined.abnormalClosure } as @Sendable () -> NWProtocolWebSocket.CloseCode.Defined)
    } else {
        try обработать("Network.NWProtocolWebSocket.CloseCode.Defined.abnormalClosure()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.NWProtocolWebSocket.CloseCode.Defined.rawValue(NWProtocolWebSocket.CloseCode.Defined)", { $0.rawValue } as @Sendable (NWProtocolWebSocket.CloseCode.Defined) -> UInt16)
    } else {
        try обработать("Network.NWProtocolWebSocket.CloseCode.Defined.rawValue(NWProtocolWebSocket.CloseCode.Defined)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13701(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.NWProtocolWebSocket.CloseCode.Defined.init(rawValue:UInt16)", { NWProtocolWebSocket.CloseCode.Defined(rawValue: $0) } as @Sendable (UInt16) -> NWProtocolWebSocket.CloseCode.Defined?)
    } else {
        try обработать("Network.NWProtocolWebSocket.CloseCode.Defined.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.NWProtocolWebSocket.CloseCode.Defined.rawValue(NWProtocolWebSocket.CloseCode.Defined)", { $0.rawValue } as @Sendable (NWProtocolWebSocket.CloseCode.Defined) -> UInt16)
    } else {
        try обработать("Network.NWProtocolWebSocket.CloseCode.Defined.rawValue(NWProtocolWebSocket.CloseCode.Defined)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13704(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.NWProtocolWebSocket.Opcode.binary()", { NWProtocolWebSocket.Opcode.binary } as @Sendable () -> NWProtocolWebSocket.Opcode)
    } else {
        try обработать("Network.NWProtocolWebSocket.Opcode.binary()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.NWProtocolWebSocket.Opcode.rawValue(NWProtocolWebSocket.Opcode)", { $0.rawValue } as @Sendable (NWProtocolWebSocket.Opcode) -> UInt8)
    } else {
        try обработать("Network.NWProtocolWebSocket.Opcode.rawValue(NWProtocolWebSocket.Opcode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13707(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.NWProtocolWebSocket.Opcode.init(rawValue:UInt8)", { NWProtocolWebSocket.Opcode(rawValue: $0) } as @Sendable (UInt8) -> NWProtocolWebSocket.Opcode?)
    } else {
        try обработать("Network.NWProtocolWebSocket.Opcode.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.NWProtocolWebSocket.Opcode.rawValue(NWProtocolWebSocket.Opcode)", { $0.rawValue } as @Sendable (NWProtocolWebSocket.Opcode) -> UInt8)
    } else {
        try обработать("Network.NWProtocolWebSocket.Opcode.rawValue(NWProtocolWebSocket.Opcode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13710(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_browser_state_t.init(rawValue:UInt32)", { nw_browser_state_t(rawValue: $0) } as @Sendable (UInt32) -> nw_browser_state_t)
    } else {
        try обработать("Network.nw_browser_state_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_browser_state_t.rawValue(nw_browser_state_t)", { $0.rawValue } as @Sendable (nw_browser_state_t) -> UInt32)
    } else {
        try обработать("Network.nw_browser_state_t.rawValue(nw_browser_state_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13713(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_connection_group_state_t.init(rawValue:UInt32)", { nw_connection_group_state_t(rawValue: $0) } as @Sendable (UInt32) -> nw_connection_group_state_t)
    } else {
        try обработать("Network.nw_connection_group_state_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_connection_group_state_t.rawValue(nw_connection_group_state_t)", { $0.rawValue } as @Sendable (nw_connection_group_state_t) -> UInt32)
    } else {
        try обработать("Network.nw_connection_group_state_t.rawValue(nw_connection_group_state_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13716(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_connection_state_t.init(rawValue:UInt32)", { nw_connection_state_t(rawValue: $0) } as @Sendable (UInt32) -> nw_connection_state_t)
    } else {
        try обработать("Network.nw_connection_state_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_connection_state_t.rawValue(nw_connection_state_t)", { $0.rawValue } as @Sendable (nw_connection_state_t) -> UInt32)
    } else {
        try обработать("Network.nw_connection_state_t.rawValue(nw_connection_state_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13719(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_data_transfer_report_state_t.init(rawValue:UInt32)", { nw_data_transfer_report_state_t(rawValue: $0) } as @Sendable (UInt32) -> nw_data_transfer_report_state_t)
    } else {
        try обработать("Network.nw_data_transfer_report_state_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_data_transfer_report_state_t.rawValue(nw_data_transfer_report_state_t)", { $0.rawValue } as @Sendable (nw_data_transfer_report_state_t) -> UInt32)
    } else {
        try обработать("Network.nw_data_transfer_report_state_t.rawValue(nw_data_transfer_report_state_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13722(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_endpoint_type_t.init(rawValue:UInt32)", { nw_endpoint_type_t(rawValue: $0) } as @Sendable (UInt32) -> nw_endpoint_type_t)
    } else {
        try обработать("Network.nw_endpoint_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_endpoint_type_t.rawValue(nw_endpoint_type_t)", { $0.rawValue } as @Sendable (nw_endpoint_type_t) -> UInt32)
    } else {
        try обработать("Network.nw_endpoint_type_t.rawValue(nw_endpoint_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13725(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_error_domain_t.init(rawValue:UInt32)", { nw_error_domain_t(rawValue: $0) } as @Sendable (UInt32) -> nw_error_domain_t)
    } else {
        try обработать("Network.nw_error_domain_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_error_domain_t.rawValue(nw_error_domain_t)", { $0.rawValue } as @Sendable (nw_error_domain_t) -> UInt32)
    } else {
        try обработать("Network.nw_error_domain_t.rawValue(nw_error_domain_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13728(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_ethernet_channel_state_t.init(rawValue:UInt32)", { nw_ethernet_channel_state_t(rawValue: $0) } as @Sendable (UInt32) -> nw_ethernet_channel_state_t)
    } else {
        try обработать("Network.nw_ethernet_channel_state_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_ethernet_channel_state_t.rawValue(nw_ethernet_channel_state_t)", { $0.rawValue } as @Sendable (nw_ethernet_channel_state_t) -> UInt32)
    } else {
        try обработать("Network.nw_ethernet_channel_state_t.rawValue(nw_ethernet_channel_state_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13731(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_framer_start_result_t.init(rawValue:UInt32)", { nw_framer_start_result_t(rawValue: $0) } as @Sendable (UInt32) -> nw_framer_start_result_t)
    } else {
        try обработать("Network.nw_framer_start_result_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_framer_start_result_t.rawValue(nw_framer_start_result_t)", { $0.rawValue } as @Sendable (nw_framer_start_result_t) -> UInt32)
    } else {
        try обработать("Network.nw_framer_start_result_t.rawValue(nw_framer_start_result_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13734(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_interface_radio_type_t.init(rawValue:UInt32)", { nw_interface_radio_type_t(rawValue: $0) } as @Sendable (UInt32) -> nw_interface_radio_type_t)
    } else {
        try обработать("Network.nw_interface_radio_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_interface_radio_type_t.rawValue(nw_interface_radio_type_t)", { $0.rawValue } as @Sendable (nw_interface_radio_type_t) -> UInt32)
    } else {
        try обработать("Network.nw_interface_radio_type_t.rawValue(nw_interface_radio_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13737(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_interface_type_t.init(rawValue:UInt32)", { nw_interface_type_t(rawValue: $0) } as @Sendable (UInt32) -> nw_interface_type_t)
    } else {
        try обработать("Network.nw_interface_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_interface_type_t.rawValue(nw_interface_type_t)", { $0.rawValue } as @Sendable (nw_interface_type_t) -> UInt32)
    } else {
        try обработать("Network.nw_interface_type_t.rawValue(nw_interface_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13740(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_ip_ecn_flag_t.init(rawValue:UInt32)", { nw_ip_ecn_flag_t(rawValue: $0) } as @Sendable (UInt32) -> nw_ip_ecn_flag_t)
    } else {
        try обработать("Network.nw_ip_ecn_flag_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_ip_ecn_flag_t.rawValue(nw_ip_ecn_flag_t)", { $0.rawValue } as @Sendable (nw_ip_ecn_flag_t) -> UInt32)
    } else {
        try обработать("Network.nw_ip_ecn_flag_t.rawValue(nw_ip_ecn_flag_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13743(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_ip_local_address_preference_t.init(rawValue:UInt32)", { nw_ip_local_address_preference_t(rawValue: $0) } as @Sendable (UInt32) -> nw_ip_local_address_preference_t)
    } else {
        try обработать("Network.nw_ip_local_address_preference_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_ip_local_address_preference_t.rawValue(nw_ip_local_address_preference_t)", { $0.rawValue } as @Sendable (nw_ip_local_address_preference_t) -> UInt32)
    } else {
        try обработать("Network.nw_ip_local_address_preference_t.rawValue(nw_ip_local_address_preference_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13746(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_ip_version_t.init(rawValue:UInt32)", { nw_ip_version_t(rawValue: $0) } as @Sendable (UInt32) -> nw_ip_version_t)
    } else {
        try обработать("Network.nw_ip_version_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_ip_version_t.rawValue(nw_ip_version_t)", { $0.rawValue } as @Sendable (nw_ip_version_t) -> UInt32)
    } else {
        try обработать("Network.nw_ip_version_t.rawValue(nw_ip_version_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13749(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_link_quality_t.init(rawValue:UInt8)", { nw_link_quality_t(rawValue: $0) } as @Sendable (UInt8) -> nw_link_quality_t)
    } else {
        try обработать("Network.nw_link_quality_t.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_link_quality_t.rawValue(nw_link_quality_t)", { $0.rawValue } as @Sendable (nw_link_quality_t) -> UInt8)
    } else {
        try обработать("Network.nw_link_quality_t.rawValue(nw_link_quality_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13752(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_listener_state_t.init(rawValue:UInt32)", { nw_listener_state_t(rawValue: $0) } as @Sendable (UInt32) -> nw_listener_state_t)
    } else {
        try обработать("Network.nw_listener_state_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_listener_state_t.rawValue(nw_listener_state_t)", { $0.rawValue } as @Sendable (nw_listener_state_t) -> UInt32)
    } else {
        try обработать("Network.nw_listener_state_t.rawValue(nw_listener_state_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13755(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_multipath_service_t.init(rawValue:UInt32)", { nw_multipath_service_t(rawValue: $0) } as @Sendable (UInt32) -> nw_multipath_service_t)
    } else {
        try обработать("Network.nw_multipath_service_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_multipath_service_t.rawValue(nw_multipath_service_t)", { $0.rawValue } as @Sendable (nw_multipath_service_t) -> UInt32)
    } else {
        try обработать("Network.nw_multipath_service_t.rawValue(nw_multipath_service_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13758(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_multipath_version_t.init(rawValue:Int32)", { nw_multipath_version_t(rawValue: $0) } as @Sendable (Int32) -> nw_multipath_version_t)
    } else {
        try обработать("Network.nw_multipath_version_t.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_multipath_version_t.rawValue(nw_multipath_version_t)", { $0.rawValue } as @Sendable (nw_multipath_version_t) -> Int32)
    } else {
        try обработать("Network.nw_multipath_version_t.rawValue(nw_multipath_version_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13761(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_parameters_attribution_t.developer()", { nw_parameters_attribution_t.developer } as @Sendable () -> nw_parameters_attribution_t)
    } else {
        try обработать("Network.nw_parameters_attribution_t.developer()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_parameters_attribution_t.rawValue(nw_parameters_attribution_t)", { $0.rawValue } as @Sendable (nw_parameters_attribution_t) -> UInt8)
    } else {
        try обработать("Network.nw_parameters_attribution_t.rawValue(nw_parameters_attribution_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13764(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_parameters_attribution_t.init(rawValue:UInt8)", { nw_parameters_attribution_t(rawValue: $0) } as @Sendable (UInt8) -> nw_parameters_attribution_t?)
    } else {
        try обработать("Network.nw_parameters_attribution_t.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_parameters_attribution_t.rawValue(nw_parameters_attribution_t)", { $0.rawValue } as @Sendable (nw_parameters_attribution_t) -> UInt8)
    } else {
        try обработать("Network.nw_parameters_attribution_t.rawValue(nw_parameters_attribution_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13767(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_parameters_expired_dns_behavior_t.init(rawValue:UInt32)", { nw_parameters_expired_dns_behavior_t(rawValue: $0) } as @Sendable (UInt32) -> nw_parameters_expired_dns_behavior_t)
    } else {
        try обработать("Network.nw_parameters_expired_dns_behavior_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_parameters_expired_dns_behavior_t.rawValue(nw_parameters_expired_dns_behavior_t)", { $0.rawValue } as @Sendable (nw_parameters_expired_dns_behavior_t) -> UInt32)
    } else {
        try обработать("Network.nw_parameters_expired_dns_behavior_t.rawValue(nw_parameters_expired_dns_behavior_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13770(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_path_status_t.init(rawValue:UInt32)", { nw_path_status_t(rawValue: $0) } as @Sendable (UInt32) -> nw_path_status_t)
    } else {
        try обработать("Network.nw_path_status_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_path_status_t.rawValue(nw_path_status_t)", { $0.rawValue } as @Sendable (nw_path_status_t) -> UInt32)
    } else {
        try обработать("Network.nw_path_status_t.rawValue(nw_path_status_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13773(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_path_unsatisfied_reason_t.init(rawValue:UInt32)", { nw_path_unsatisfied_reason_t(rawValue: $0) } as @Sendable (UInt32) -> nw_path_unsatisfied_reason_t)
    } else {
        try обработать("Network.nw_path_unsatisfied_reason_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_path_unsatisfied_reason_t.rawValue(nw_path_unsatisfied_reason_t)", { $0.rawValue } as @Sendable (nw_path_unsatisfied_reason_t) -> UInt32)
    } else {
        try обработать("Network.nw_path_unsatisfied_reason_t.rawValue(nw_path_unsatisfied_reason_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13776(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_quic_stream_type_t.init(rawValue:UInt32)", { nw_quic_stream_type_t(rawValue: $0) } as @Sendable (UInt32) -> nw_quic_stream_type_t)
    } else {
        try обработать("Network.nw_quic_stream_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_quic_stream_type_t.rawValue(nw_quic_stream_type_t)", { $0.rawValue } as @Sendable (nw_quic_stream_type_t) -> UInt32)
    } else {
        try обработать("Network.nw_quic_stream_type_t.rawValue(nw_quic_stream_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13779(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_report_resolution_protocol_t.init(rawValue:UInt32)", { nw_report_resolution_protocol_t(rawValue: $0) } as @Sendable (UInt32) -> nw_report_resolution_protocol_t)
    } else {
        try обработать("Network.nw_report_resolution_protocol_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_report_resolution_protocol_t.rawValue(nw_report_resolution_protocol_t)", { $0.rawValue } as @Sendable (nw_report_resolution_protocol_t) -> UInt32)
    } else {
        try обработать("Network.nw_report_resolution_protocol_t.rawValue(nw_report_resolution_protocol_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13782(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_report_resolution_source_t.init(rawValue:UInt32)", { nw_report_resolution_source_t(rawValue: $0) } as @Sendable (UInt32) -> nw_report_resolution_source_t)
    } else {
        try обработать("Network.nw_report_resolution_source_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_report_resolution_source_t.rawValue(nw_report_resolution_source_t)", { $0.rawValue } as @Sendable (nw_report_resolution_source_t) -> UInt32)
    } else {
        try обработать("Network.nw_report_resolution_source_t.rawValue(nw_report_resolution_source_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13785(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_service_class_t.init(rawValue:UInt32)", { nw_service_class_t(rawValue: $0) } as @Sendable (UInt32) -> nw_service_class_t)
    } else {
        try обработать("Network.nw_service_class_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_service_class_t.rawValue(nw_service_class_t)", { $0.rawValue } as @Sendable (nw_service_class_t) -> UInt32)
    } else {
        try обработать("Network.nw_service_class_t.rawValue(nw_service_class_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13788(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_txt_record_find_key_t.init(rawValue:UInt32)", { nw_txt_record_find_key_t(rawValue: $0) } as @Sendable (UInt32) -> nw_txt_record_find_key_t)
    } else {
        try обработать("Network.nw_txt_record_find_key_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_txt_record_find_key_t.rawValue(nw_txt_record_find_key_t)", { $0.rawValue } as @Sendable (nw_txt_record_find_key_t) -> UInt32)
    } else {
        try обработать("Network.nw_txt_record_find_key_t.rawValue(nw_txt_record_find_key_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13791(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_ws_close_code_t.init(rawValue:UInt32)", { nw_ws_close_code_t(rawValue: $0) } as @Sendable (UInt32) -> nw_ws_close_code_t)
    } else {
        try обработать("Network.nw_ws_close_code_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_ws_close_code_t.rawValue(nw_ws_close_code_t)", { $0.rawValue } as @Sendable (nw_ws_close_code_t) -> UInt32)
    } else {
        try обработать("Network.nw_ws_close_code_t.rawValue(nw_ws_close_code_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13794(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_ws_opcode_t.init(rawValue:Int32)", { nw_ws_opcode_t(rawValue: $0) } as @Sendable (Int32) -> nw_ws_opcode_t)
    } else {
        try обработать("Network.nw_ws_opcode_t.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_ws_opcode_t.rawValue(nw_ws_opcode_t)", { $0.rawValue } as @Sendable (nw_ws_opcode_t) -> Int32)
    } else {
        try обработать("Network.nw_ws_opcode_t.rawValue(nw_ws_opcode_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13797(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_ws_response_status_t.init(rawValue:UInt32)", { nw_ws_response_status_t(rawValue: $0) } as @Sendable (UInt32) -> nw_ws_response_status_t)
    } else {
        try обработать("Network.nw_ws_response_status_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_ws_response_status_t.rawValue(nw_ws_response_status_t)", { $0.rawValue } as @Sendable (nw_ws_response_status_t) -> UInt32)
    } else {
        try обработать("Network.nw_ws_response_status_t.rawValue(nw_ws_response_status_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть13800(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_ws_version_t.init(rawValue:UInt32)", { nw_ws_version_t(rawValue: $0) } as @Sendable (UInt32) -> nw_ws_version_t)
    } else {
        try обработать("Network.nw_ws_version_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_ws_version_t.rawValue(nw_ws_version_t)", { $0.rawValue } as @Sendable (nw_ws_version_t) -> UInt32)
    } else {
        try обработать("Network.nw_ws_version_t.rawValue(nw_ws_version_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
