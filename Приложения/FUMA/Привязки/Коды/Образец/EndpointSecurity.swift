// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import EndpointSecurity
import Foundation

@MainActor func примерEndpointSecurity(_ значения: inout [String: String]) {
    значения["EndpointSecurity.es_action_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_action_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_address_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_address_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_auth_result_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_auth_result_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_authentication_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_authentication_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_authorization_rule_class_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_authorization_rule_class_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_auto_unlock_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_auto_unlock_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_bootstrap_target_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_bootstrap_target_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_btm_item_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_btm_item_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_clear_cache_result_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_clear_cache_result_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_coalition_task_role_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_coalition_task_role_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_cs_validation_category_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_cs_validation_category_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_deadline_miss_mode_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_deadline_miss_mode_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_destination_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_destination_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_event_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_event_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_gatekeeper_user_override_file_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_gatekeeper_user_override_file_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_get_task_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_get_task_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_mount_disposition_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_mount_disposition_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_mute_inversion_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_mute_inversion_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_mute_inverted_return_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_mute_inverted_return_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_mute_path_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_mute_path_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_new_client_result_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_new_client_result_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_od_account_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_od_account_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_od_member_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_od_member_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_od_record_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_od_record_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_openssh_login_result_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_openssh_login_result_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_proc_check_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_proc_check_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_proc_suspend_resume_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_proc_suspend_resume_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_profile_source_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_profile_source_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_respond_result_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_respond_result_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_result_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_result_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_return_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_return_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_set_or_clear_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_set_or_clear_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_sudo_plugin_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_sudo_plugin_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_tcc_authorization_reason_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_tcc_authorization_reason_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_tcc_authorization_right_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_tcc_authorization_right_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_tcc_event_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_tcc_event_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_tcc_identity_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_tcc_identity_type_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_touchid_mode_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_touchid_mode_t(rawValue: n).rawValue }
    значения["EndpointSecurity.es_xpc_domain_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in es_xpc_domain_type_t(rawValue: n).rawValue }
}
