// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Darwin
import Foundation

@MainActor func примерDarwin(_ числа: inout [String: String]) {
    числа["Darwin.mach_vm_range_flags_t.init(rawValue:UInt64)"] = подобрать { (n: UInt64) -> UInt64? in mach_vm_range_flags_t(rawValue: n).rawValue }
    числа["Darwin.mach_vm_range_flavor_t.init(rawValue:UInt32)"] = String(mach_vm_range_flavor_t.MACH_VM_RANGE_FLAVOR_INVALID.rawValue as UInt32)
    числа["Darwin.mach_vm_range_tag_t.init(rawValue:UInt16)"] = String(mach_vm_range_tag_t.MACH_VM_RANGE_DATA.rawValue as UInt16)
    числа["Darwin.malloc_zone_malloc_options_t.init(rawValue:UInt64)"] = String(malloc_zone_malloc_options_t.canonicalTag.rawValue as UInt64)
    числа["Darwin.mpo_flags_t.init(rawValue:UInt32)"] = String(mpo_flags_t.MPO_CONNECTION_PORT.rawValue as UInt32)
    числа["Darwin.os_security_config_t.init(rawValue:UInt64)"] = String(os_security_config_t.guardObjects.rawValue as UInt64)
    числа["Darwin.panic_with_data_flags.init(rawValue:UInt32)"] = String(panic_with_data_flags.PANIC_WITH_DATA_FLAGS_EXCLAVE_STACKSHOT.rawValue as UInt32)
    числа["Darwin.virtual_memory_guard_exception_code_t.init(rawValue:UInt32)"] = String(virtual_memory_guard_exception_code_t.GUARD_EXC_COW_DEFEATURED_COPY_DENIED.rawValue as UInt32)
    числа["Darwin.vnode_verify_kind_t.init(rawValue:UInt32)"] = String(vnode_verify_kind_t.VK_HASH_SHA3_256.rawValue as UInt32)
}
