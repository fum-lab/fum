// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import EndpointSecurity
import Foundation
@MainActor func часть6468(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_action_type_t.init(rawValue:UInt32)", { es_action_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_action_type_t)
    } else {
        try обработать("EndpointSecurity.es_action_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_action_type_t.rawValue(es_action_type_t)", { $0.rawValue } as @Sendable (es_action_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_action_type_t.rawValue(es_action_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6471(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_address_type_t.init(rawValue:UInt32)", { es_address_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_address_type_t)
    } else {
        try обработать("EndpointSecurity.es_address_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_address_type_t.rawValue(es_address_type_t)", { $0.rawValue } as @Sendable (es_address_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_address_type_t.rawValue(es_address_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6474(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_auth_result_t.init(rawValue:UInt32)", { es_auth_result_t(rawValue: $0) } as @Sendable (UInt32) -> es_auth_result_t)
    } else {
        try обработать("EndpointSecurity.es_auth_result_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_auth_result_t.rawValue(es_auth_result_t)", { $0.rawValue } as @Sendable (es_auth_result_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_auth_result_t.rawValue(es_auth_result_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6477(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_authentication_type_t.init(rawValue:UInt32)", { es_authentication_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_authentication_type_t)
    } else {
        try обработать("EndpointSecurity.es_authentication_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_authentication_type_t.rawValue(es_authentication_type_t)", { $0.rawValue } as @Sendable (es_authentication_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_authentication_type_t.rawValue(es_authentication_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6480(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_authorization_rule_class_t.init(rawValue:UInt32)", { es_authorization_rule_class_t(rawValue: $0) } as @Sendable (UInt32) -> es_authorization_rule_class_t)
    } else {
        try обработать("EndpointSecurity.es_authorization_rule_class_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_authorization_rule_class_t.rawValue(es_authorization_rule_class_t)", { $0.rawValue } as @Sendable (es_authorization_rule_class_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_authorization_rule_class_t.rawValue(es_authorization_rule_class_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6483(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_auto_unlock_type_t.init(rawValue:UInt32)", { es_auto_unlock_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_auto_unlock_type_t)
    } else {
        try обработать("EndpointSecurity.es_auto_unlock_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_auto_unlock_type_t.rawValue(es_auto_unlock_type_t)", { $0.rawValue } as @Sendable (es_auto_unlock_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_auto_unlock_type_t.rawValue(es_auto_unlock_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6486(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_bootstrap_target_type_t.init(rawValue:UInt32)", { es_bootstrap_target_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_bootstrap_target_type_t)
    } else {
        try обработать("EndpointSecurity.es_bootstrap_target_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_bootstrap_target_type_t.rawValue(es_bootstrap_target_type_t)", { $0.rawValue } as @Sendable (es_bootstrap_target_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_bootstrap_target_type_t.rawValue(es_bootstrap_target_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6489(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_btm_item_type_t.init(rawValue:UInt32)", { es_btm_item_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_btm_item_type_t)
    } else {
        try обработать("EndpointSecurity.es_btm_item_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_btm_item_type_t.rawValue(es_btm_item_type_t)", { $0.rawValue } as @Sendable (es_btm_item_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_btm_item_type_t.rawValue(es_btm_item_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6492(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_clear_cache_result_t.init(rawValue:UInt32)", { es_clear_cache_result_t(rawValue: $0) } as @Sendable (UInt32) -> es_clear_cache_result_t)
    } else {
        try обработать("EndpointSecurity.es_clear_cache_result_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_clear_cache_result_t.rawValue(es_clear_cache_result_t)", { $0.rawValue } as @Sendable (es_clear_cache_result_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_clear_cache_result_t.rawValue(es_clear_cache_result_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6495(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_coalition_task_role_t.init(rawValue:UInt32)", { es_coalition_task_role_t(rawValue: $0) } as @Sendable (UInt32) -> es_coalition_task_role_t)
    } else {
        try обработать("EndpointSecurity.es_coalition_task_role_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_coalition_task_role_t.rawValue(es_coalition_task_role_t)", { $0.rawValue } as @Sendable (es_coalition_task_role_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_coalition_task_role_t.rawValue(es_coalition_task_role_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6498(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_cs_validation_category_t.init(rawValue:UInt32)", { es_cs_validation_category_t(rawValue: $0) } as @Sendable (UInt32) -> es_cs_validation_category_t)
    } else {
        try обработать("EndpointSecurity.es_cs_validation_category_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_cs_validation_category_t.rawValue(es_cs_validation_category_t)", { $0.rawValue } as @Sendable (es_cs_validation_category_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_cs_validation_category_t.rawValue(es_cs_validation_category_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6501(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_deadline_miss_mode_t.init(rawValue:UInt32)", { es_deadline_miss_mode_t(rawValue: $0) } as @Sendable (UInt32) -> es_deadline_miss_mode_t)
    } else {
        try обработать("EndpointSecurity.es_deadline_miss_mode_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_deadline_miss_mode_t.rawValue(es_deadline_miss_mode_t)", { $0.rawValue } as @Sendable (es_deadline_miss_mode_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_deadline_miss_mode_t.rawValue(es_deadline_miss_mode_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6504(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_destination_type_t.init(rawValue:UInt32)", { es_destination_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_destination_type_t)
    } else {
        try обработать("EndpointSecurity.es_destination_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_destination_type_t.rawValue(es_destination_type_t)", { $0.rawValue } as @Sendable (es_destination_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_destination_type_t.rawValue(es_destination_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6507(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_event_type_t.init(rawValue:UInt32)", { es_event_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_event_type_t)
    } else {
        try обработать("EndpointSecurity.es_event_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_event_type_t.rawValue(es_event_type_t)", { $0.rawValue } as @Sendable (es_event_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_event_type_t.rawValue(es_event_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6510(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_gatekeeper_user_override_file_type_t.init(rawValue:UInt32)", { es_gatekeeper_user_override_file_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_gatekeeper_user_override_file_type_t)
    } else {
        try обработать("EndpointSecurity.es_gatekeeper_user_override_file_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_gatekeeper_user_override_file_type_t.rawValue(es_gatekeeper_user_override_file_type_t)", { $0.rawValue } as @Sendable (es_gatekeeper_user_override_file_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_gatekeeper_user_override_file_type_t.rawValue(es_gatekeeper_user_override_file_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6513(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_get_task_type_t.init(rawValue:UInt32)", { es_get_task_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_get_task_type_t)
    } else {
        try обработать("EndpointSecurity.es_get_task_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_get_task_type_t.rawValue(es_get_task_type_t)", { $0.rawValue } as @Sendable (es_get_task_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_get_task_type_t.rawValue(es_get_task_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6516(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_mount_disposition_t.init(rawValue:UInt32)", { es_mount_disposition_t(rawValue: $0) } as @Sendable (UInt32) -> es_mount_disposition_t)
    } else {
        try обработать("EndpointSecurity.es_mount_disposition_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_mount_disposition_t.rawValue(es_mount_disposition_t)", { $0.rawValue } as @Sendable (es_mount_disposition_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_mount_disposition_t.rawValue(es_mount_disposition_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6519(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_mute_inversion_type_t.init(rawValue:UInt32)", { es_mute_inversion_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_mute_inversion_type_t)
    } else {
        try обработать("EndpointSecurity.es_mute_inversion_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_mute_inversion_type_t.rawValue(es_mute_inversion_type_t)", { $0.rawValue } as @Sendable (es_mute_inversion_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_mute_inversion_type_t.rawValue(es_mute_inversion_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6522(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_mute_inverted_return_t.init(rawValue:UInt32)", { es_mute_inverted_return_t(rawValue: $0) } as @Sendable (UInt32) -> es_mute_inverted_return_t)
    } else {
        try обработать("EndpointSecurity.es_mute_inverted_return_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_mute_inverted_return_t.rawValue(es_mute_inverted_return_t)", { $0.rawValue } as @Sendable (es_mute_inverted_return_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_mute_inverted_return_t.rawValue(es_mute_inverted_return_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6525(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_mute_path_type_t.init(rawValue:UInt32)", { es_mute_path_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_mute_path_type_t)
    } else {
        try обработать("EndpointSecurity.es_mute_path_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_mute_path_type_t.rawValue(es_mute_path_type_t)", { $0.rawValue } as @Sendable (es_mute_path_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_mute_path_type_t.rawValue(es_mute_path_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6528(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_new_client_result_t.init(rawValue:UInt32)", { es_new_client_result_t(rawValue: $0) } as @Sendable (UInt32) -> es_new_client_result_t)
    } else {
        try обработать("EndpointSecurity.es_new_client_result_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_new_client_result_t.rawValue(es_new_client_result_t)", { $0.rawValue } as @Sendable (es_new_client_result_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_new_client_result_t.rawValue(es_new_client_result_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6531(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_od_account_type_t.init(rawValue:UInt32)", { es_od_account_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_od_account_type_t)
    } else {
        try обработать("EndpointSecurity.es_od_account_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_od_account_type_t.rawValue(es_od_account_type_t)", { $0.rawValue } as @Sendable (es_od_account_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_od_account_type_t.rawValue(es_od_account_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6534(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_od_member_type_t.init(rawValue:UInt32)", { es_od_member_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_od_member_type_t)
    } else {
        try обработать("EndpointSecurity.es_od_member_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_od_member_type_t.rawValue(es_od_member_type_t)", { $0.rawValue } as @Sendable (es_od_member_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_od_member_type_t.rawValue(es_od_member_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6537(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_od_record_type_t.init(rawValue:UInt32)", { es_od_record_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_od_record_type_t)
    } else {
        try обработать("EndpointSecurity.es_od_record_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_od_record_type_t.rawValue(es_od_record_type_t)", { $0.rawValue } as @Sendable (es_od_record_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_od_record_type_t.rawValue(es_od_record_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6540(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_openssh_login_result_type_t.init(rawValue:UInt32)", { es_openssh_login_result_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_openssh_login_result_type_t)
    } else {
        try обработать("EndpointSecurity.es_openssh_login_result_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_openssh_login_result_type_t.rawValue(es_openssh_login_result_type_t)", { $0.rawValue } as @Sendable (es_openssh_login_result_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_openssh_login_result_type_t.rawValue(es_openssh_login_result_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6543(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_proc_check_type_t.init(rawValue:UInt32)", { es_proc_check_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_proc_check_type_t)
    } else {
        try обработать("EndpointSecurity.es_proc_check_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_proc_check_type_t.rawValue(es_proc_check_type_t)", { $0.rawValue } as @Sendable (es_proc_check_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_proc_check_type_t.rawValue(es_proc_check_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6546(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_proc_suspend_resume_type_t.init(rawValue:UInt32)", { es_proc_suspend_resume_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_proc_suspend_resume_type_t)
    } else {
        try обработать("EndpointSecurity.es_proc_suspend_resume_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_proc_suspend_resume_type_t.rawValue(es_proc_suspend_resume_type_t)", { $0.rawValue } as @Sendable (es_proc_suspend_resume_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_proc_suspend_resume_type_t.rawValue(es_proc_suspend_resume_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6549(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_profile_source_t.init(rawValue:UInt32)", { es_profile_source_t(rawValue: $0) } as @Sendable (UInt32) -> es_profile_source_t)
    } else {
        try обработать("EndpointSecurity.es_profile_source_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_profile_source_t.rawValue(es_profile_source_t)", { $0.rawValue } as @Sendable (es_profile_source_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_profile_source_t.rawValue(es_profile_source_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6552(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_respond_result_t.init(rawValue:UInt32)", { es_respond_result_t(rawValue: $0) } as @Sendable (UInt32) -> es_respond_result_t)
    } else {
        try обработать("EndpointSecurity.es_respond_result_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_respond_result_t.rawValue(es_respond_result_t)", { $0.rawValue } as @Sendable (es_respond_result_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_respond_result_t.rawValue(es_respond_result_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6555(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_result_type_t.init(rawValue:UInt32)", { es_result_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_result_type_t)
    } else {
        try обработать("EndpointSecurity.es_result_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_result_type_t.rawValue(es_result_type_t)", { $0.rawValue } as @Sendable (es_result_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_result_type_t.rawValue(es_result_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6558(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_return_t.init(rawValue:UInt32)", { es_return_t(rawValue: $0) } as @Sendable (UInt32) -> es_return_t)
    } else {
        try обработать("EndpointSecurity.es_return_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_return_t.rawValue(es_return_t)", { $0.rawValue } as @Sendable (es_return_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_return_t.rawValue(es_return_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6561(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_set_or_clear_t.init(rawValue:UInt32)", { es_set_or_clear_t(rawValue: $0) } as @Sendable (UInt32) -> es_set_or_clear_t)
    } else {
        try обработать("EndpointSecurity.es_set_or_clear_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_set_or_clear_t.rawValue(es_set_or_clear_t)", { $0.rawValue } as @Sendable (es_set_or_clear_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_set_or_clear_t.rawValue(es_set_or_clear_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6564(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_sudo_plugin_type_t.init(rawValue:UInt32)", { es_sudo_plugin_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_sudo_plugin_type_t)
    } else {
        try обработать("EndpointSecurity.es_sudo_plugin_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_sudo_plugin_type_t.rawValue(es_sudo_plugin_type_t)", { $0.rawValue } as @Sendable (es_sudo_plugin_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_sudo_plugin_type_t.rawValue(es_sudo_plugin_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6567(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_tcc_authorization_reason_t.init(rawValue:UInt32)", { es_tcc_authorization_reason_t(rawValue: $0) } as @Sendable (UInt32) -> es_tcc_authorization_reason_t)
    } else {
        try обработать("EndpointSecurity.es_tcc_authorization_reason_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_tcc_authorization_reason_t.rawValue(es_tcc_authorization_reason_t)", { $0.rawValue } as @Sendable (es_tcc_authorization_reason_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_tcc_authorization_reason_t.rawValue(es_tcc_authorization_reason_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6570(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_tcc_authorization_right_t.init(rawValue:UInt32)", { es_tcc_authorization_right_t(rawValue: $0) } as @Sendable (UInt32) -> es_tcc_authorization_right_t)
    } else {
        try обработать("EndpointSecurity.es_tcc_authorization_right_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_tcc_authorization_right_t.rawValue(es_tcc_authorization_right_t)", { $0.rawValue } as @Sendable (es_tcc_authorization_right_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_tcc_authorization_right_t.rawValue(es_tcc_authorization_right_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6573(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_tcc_event_type_t.init(rawValue:UInt32)", { es_tcc_event_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_tcc_event_type_t)
    } else {
        try обработать("EndpointSecurity.es_tcc_event_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_tcc_event_type_t.rawValue(es_tcc_event_type_t)", { $0.rawValue } as @Sendable (es_tcc_event_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_tcc_event_type_t.rawValue(es_tcc_event_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6576(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_tcc_identity_type_t.init(rawValue:UInt32)", { es_tcc_identity_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_tcc_identity_type_t)
    } else {
        try обработать("EndpointSecurity.es_tcc_identity_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_tcc_identity_type_t.rawValue(es_tcc_identity_type_t)", { $0.rawValue } as @Sendable (es_tcc_identity_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_tcc_identity_type_t.rawValue(es_tcc_identity_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6579(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_touchid_mode_t.init(rawValue:UInt32)", { es_touchid_mode_t(rawValue: $0) } as @Sendable (UInt32) -> es_touchid_mode_t)
    } else {
        try обработать("EndpointSecurity.es_touchid_mode_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_touchid_mode_t.rawValue(es_touchid_mode_t)", { $0.rawValue } as @Sendable (es_touchid_mode_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_touchid_mode_t.rawValue(es_touchid_mode_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6582(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_xpc_domain_type_t.init(rawValue:UInt32)", { es_xpc_domain_type_t(rawValue: $0) } as @Sendable (UInt32) -> es_xpc_domain_type_t)
    } else {
        try обработать("EndpointSecurity.es_xpc_domain_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "EndpointSecurity.es_xpc_domain_type_t.rawValue(es_xpc_domain_type_t)", { $0.rawValue } as @Sendable (es_xpc_domain_type_t) -> UInt32)
    } else {
        try обработать("EndpointSecurity.es_xpc_domain_type_t.rawValue(es_xpc_domain_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
