// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Network

@MainActor func примерNetwork(_ значения: inout [String: String]) {
    значения["Network.IPv6Address.Scope.init(rawValue:UInt8)"] = String(IPv6Address.Scope.global.rawValue as UInt8)
    значения["Network.NWBrowser.Result.Change.Flags.init(rawValue:UInt8)"] = String(NWBrowser.Result.Change.Flags.identical.rawValue as UInt8)
    значения["Network.NWEndpoint.Port.init(rawValue:UInt16)"] = String(NWEndpoint.Port.any.rawValue as UInt16)
    значения["Network.NWProtocolWebSocket.CloseCode.Defined.init(rawValue:UInt16)"] = String(NWProtocolWebSocket.CloseCode.Defined.abnormalClosure.rawValue as UInt16)
    значения["Network.NWProtocolWebSocket.Opcode.init(rawValue:UInt8)"] = String(NWProtocolWebSocket.Opcode.binary.rawValue as UInt8)
    значения["Network.nw_browser_state_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_browser_state_t(rawValue: n).rawValue }
    значения["Network.nw_connection_group_state_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_connection_group_state_t(rawValue: n).rawValue }
    значения["Network.nw_connection_state_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_connection_state_t(rawValue: n).rawValue }
    значения["Network.nw_data_transfer_report_state_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_data_transfer_report_state_t(rawValue: n).rawValue }
    значения["Network.nw_endpoint_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_endpoint_type_t(rawValue: n).rawValue }
    значения["Network.nw_error_domain_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_error_domain_t(rawValue: n).rawValue }
    значения["Network.nw_ethernet_channel_state_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_ethernet_channel_state_t(rawValue: n).rawValue }
    значения["Network.nw_framer_start_result_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_framer_start_result_t(rawValue: n).rawValue }
    значения["Network.nw_interface_radio_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_interface_radio_type_t(rawValue: n).rawValue }
    значения["Network.nw_interface_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_interface_type_t(rawValue: n).rawValue }
    значения["Network.nw_ip_ecn_flag_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_ip_ecn_flag_t(rawValue: n).rawValue }
    значения["Network.nw_ip_local_address_preference_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_ip_local_address_preference_t(rawValue: n).rawValue }
    значения["Network.nw_ip_version_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_ip_version_t(rawValue: n).rawValue }
    значения["Network.nw_link_quality_t.init(rawValue:UInt8)"] = подобрать { (n: UInt8) -> UInt8? in nw_link_quality_t(rawValue: n).rawValue }
    значения["Network.nw_listener_state_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_listener_state_t(rawValue: n).rawValue }
    значения["Network.nw_multipath_service_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_multipath_service_t(rawValue: n).rawValue }
    значения["Network.nw_multipath_version_t.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in nw_multipath_version_t(rawValue: n).rawValue }
    значения["Network.nw_parameters_attribution_t.init(rawValue:UInt8)"] = String(nw_parameters_attribution_t.developer.rawValue as UInt8)
    значения["Network.nw_parameters_expired_dns_behavior_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_parameters_expired_dns_behavior_t(rawValue: n).rawValue }
    значения["Network.nw_path_status_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_path_status_t(rawValue: n).rawValue }
    значения["Network.nw_path_unsatisfied_reason_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_path_unsatisfied_reason_t(rawValue: n).rawValue }
    значения["Network.nw_quic_stream_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_quic_stream_type_t(rawValue: n).rawValue }
    значения["Network.nw_report_resolution_protocol_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_report_resolution_protocol_t(rawValue: n).rawValue }
    значения["Network.nw_report_resolution_source_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_report_resolution_source_t(rawValue: n).rawValue }
    значения["Network.nw_service_class_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_service_class_t(rawValue: n).rawValue }
    значения["Network.nw_txt_record_find_key_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_txt_record_find_key_t(rawValue: n).rawValue }
    значения["Network.nw_ws_close_code_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_ws_close_code_t(rawValue: n).rawValue }
    значения["Network.nw_ws_opcode_t.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in nw_ws_opcode_t(rawValue: n).rawValue }
    значения["Network.nw_ws_response_status_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_ws_response_status_t(rawValue: n).rawValue }
    значения["Network.nw_ws_version_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in nw_ws_version_t(rawValue: n).rawValue }
}
