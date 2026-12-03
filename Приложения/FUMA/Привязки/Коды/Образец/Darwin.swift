// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Darwin
import Foundation

@MainActor func примерDarwin(_ значения: inout [String: String]) {
    значения["Darwin.ACTION.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in ACTION(rawValue: n).rawValue }
    значения["Darwin.BTreeKeyLimits.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in BTreeKeyLimits(rawValue: n).rawValue }
    значения["Darwin.MachErrorCode.init(rawValue:Int32)"] = String(MachErrorCode.aborted.rawValue as Int32)
    значения["Darwin.NXByteOrder.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in NXByteOrder(rawValue: n).rawValue }
    значения["Darwin.VISIT.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in VISIT(rawValue: n).rawValue }
    значения["Darwin.acl_entry_id_t.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in acl_entry_id_t(rawValue: n).rawValue }
    значения["Darwin.acl_flag_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in acl_flag_t(rawValue: n).rawValue }
    значения["Darwin.acl_perm_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in acl_perm_t(rawValue: n).rawValue }
    значения["Darwin.acl_tag_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in acl_tag_t(rawValue: n).rawValue }
    значения["Darwin.acl_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in acl_type_t(rawValue: n).rawValue }
    значения["Darwin.au_sdev_open_flags.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in au_sdev_open_flags(rawValue: n).rawValue }
    значения["Darwin.audit_session_flags.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in audit_session_flags(rawValue: n).rawValue }
    значения["Darwin.cryptex_auth_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in cryptex_auth_type_t(rawValue: n).rawValue }
    значения["Darwin.dot3Vendors.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in dot3Vendors(rawValue: n).rawValue }
    значения["Darwin.filesec_property_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in filesec_property_t(rawValue: n).rawValue }
    значения["Darwin.graftdmg_type_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in graftdmg_type_t(rawValue: n).rawValue }
    значения["Darwin.mach_port_guard_exception_codes.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in mach_port_guard_exception_codes(rawValue: n).rawValue }
    значения["Darwin.mach_vm_range_flags_t.init(rawValue:UInt64)"] = подобрать { (n: UInt64) -> UInt64? in mach_vm_range_flags_t(rawValue: n).rawValue }
    значения["Darwin.mach_vm_range_flavor_t.init(rawValue:UInt32)"] = String(mach_vm_range_flavor_t.MACH_VM_RANGE_FLAVOR_INVALID.rawValue as UInt32)
    значения["Darwin.mach_vm_range_tag_t.init(rawValue:UInt16)"] = String(mach_vm_range_tag_t.MACH_VM_RANGE_DATA.rawValue as UInt16)
    значения["Darwin.malloc_type_callsite_flags_v0_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in malloc_type_callsite_flags_v0_t(rawValue: n).rawValue }
    значения["Darwin.malloc_type_kind_v0_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in malloc_type_kind_v0_t(rawValue: n).rawValue }
    значения["Darwin.malloc_zone_malloc_options_t.init(rawValue:UInt64)"] = String(malloc_zone_malloc_options_t.canonicalTag.rawValue as UInt64)
    значения["Darwin.mpo_flags_t.init(rawValue:UInt32)"] = String(mpo_flags_t.MPO_CONNECTION_PORT.rawValue as UInt32)
    значения["Darwin.os_clockid_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in os_clockid_t(rawValue: n).rawValue }
    значения["Darwin.os_cross_arch_t.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in os_cross_arch_t(rawValue: n).rawValue }
    значения["Darwin.os_security_config_t.init(rawValue:UInt64)"] = String(os_security_config_t.guardObjects.rawValue as UInt64)
    значения["Darwin.panic_with_data_flags.init(rawValue:UInt32)"] = String(panic_with_data_flags.PANIC_WITH_DATA_FLAGS_EXCLAVE_STACKSHOT.rawValue as UInt32)
    значения["Darwin.so_tracker_action.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in so_tracker_action(rawValue: n).rawValue }
    значения["Darwin.so_tracker_attribute.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in so_tracker_attribute(rawValue: n).rawValue }
    значения["Darwin.task_inspect_flavor.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in task_inspect_flavor(rawValue: n).rawValue }
    значения["Darwin.task_latency_qos.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in task_latency_qos(rawValue: n).rawValue }
    значения["Darwin.task_role.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in task_role(rawValue: n).rawValue }
    значения["Darwin.task_shared_region_stubs_t.init(rawValue:UInt8)"] = подобрать { (n: UInt8) -> UInt8? in task_shared_region_stubs_t(rawValue: n).rawValue }
    значения["Darwin.task_throughput_qos.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in task_throughput_qos(rawValue: n).rawValue }
    значения["Darwin.uio_rw.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in uio_rw(rawValue: n).rawValue }
    значения["Darwin.virtual_memory_guard_exception_code_t.init(rawValue:UInt32)"] = String(virtual_memory_guard_exception_code_t.GUARD_EXC_COW_DEFEATURED_COPY_DENIED.rawValue as UInt32)
    значения["Darwin.vnode_verify_kind_t.init(rawValue:UInt32)"] = String(vnode_verify_kind_t.VK_HASH_SHA3_256.rawValue as UInt32)
    значения["Darwin.vtagtype.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in vtagtype(rawValue: n).rawValue }
    значения["Darwin.vtype.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in vtype(rawValue: n).rawValue }
}
