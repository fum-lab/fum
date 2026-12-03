// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Darwin
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыDarwin() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("Darwin.mach_vm_range_flags_t.rawValue(mach_vm_range_flags_t)", "UInt64", "{ $0.rawValue } as @Sendable (mach_vm_range_flags_t) -> UInt64", { $0.rawValue } as @Sendable (mach_vm_range_flags_t) -> UInt64)
        добавить("Darwin.mach_vm_range_flavor_t.rawValue(mach_vm_range_flavor_t)", "UInt32", "{ $0.rawValue } as @Sendable (mach_vm_range_flavor_t) -> UInt32", { $0.rawValue } as @Sendable (mach_vm_range_flavor_t) -> UInt32)
        добавить("Darwin.mach_vm_range_tag_t.rawValue(mach_vm_range_tag_t)", "UInt16", "{ $0.rawValue } as @Sendable (mach_vm_range_tag_t) -> UInt16", { $0.rawValue } as @Sendable (mach_vm_range_tag_t) -> UInt16)
        добавить("Darwin.malloc_zone_malloc_options_t.rawValue(malloc_zone_malloc_options_t)", "UInt64", "{ $0.rawValue } as @Sendable (malloc_zone_malloc_options_t) -> UInt64", { $0.rawValue } as @Sendable (malloc_zone_malloc_options_t) -> UInt64)
        добавить("Darwin.mpo_flags_t.rawValue(mpo_flags_t)", "UInt32", "{ $0.rawValue } as @Sendable (mpo_flags_t) -> UInt32", { $0.rawValue } as @Sendable (mpo_flags_t) -> UInt32)
        добавить("Darwin.os_security_config_t.rawValue(os_security_config_t)", "UInt64", "{ $0.rawValue } as @Sendable (os_security_config_t) -> UInt64", { $0.rawValue } as @Sendable (os_security_config_t) -> UInt64)
        добавить("Darwin.panic_with_data_flags.rawValue(panic_with_data_flags)", "UInt32", "{ $0.rawValue } as @Sendable (panic_with_data_flags) -> UInt32", { $0.rawValue } as @Sendable (panic_with_data_flags) -> UInt32)
        добавить("Darwin.virtual_memory_guard_exception_code_t.rawValue(virtual_memory_guard_exception_code_t)", "UInt32", "{ $0.rawValue } as @Sendable (virtual_memory_guard_exception_code_t) -> UInt32", { $0.rawValue } as @Sendable (virtual_memory_guard_exception_code_t) -> UInt32)
        добавить("Darwin.vnode_verify_kind_t.rawValue(vnode_verify_kind_t)", "UInt32", "{ $0.rawValue } as @Sendable (vnode_verify_kind_t) -> UInt32", { $0.rawValue } as @Sendable (vnode_verify_kind_t) -> UInt32)
    }
}
#endif
