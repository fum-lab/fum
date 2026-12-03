// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Darwin
import Foundation
@MainActor func часть4878(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.mach_vm_range_flags_t.init(rawValue:UInt64)", { mach_vm_range_flags_t(rawValue: $0) } as @Sendable (UInt64) -> mach_vm_range_flags_t)
    } else {
        try обработать("Darwin.mach_vm_range_flags_t.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.mach_vm_range_flags_t.rawValue(mach_vm_range_flags_t)", { $0.rawValue } as @Sendable (mach_vm_range_flags_t) -> UInt64)
    } else {
        try обработать("Darwin.mach_vm_range_flags_t.rawValue(mach_vm_range_flags_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4881(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.mach_vm_range_flavor_t.MACH_VM_RANGE_FLAVOR_INVALID()", { mach_vm_range_flavor_t.MACH_VM_RANGE_FLAVOR_INVALID } as @Sendable () -> mach_vm_range_flavor_t)
    } else {
        try обработать("Darwin.mach_vm_range_flavor_t.MACH_VM_RANGE_FLAVOR_INVALID()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.mach_vm_range_flavor_t.rawValue(mach_vm_range_flavor_t)", { $0.rawValue } as @Sendable (mach_vm_range_flavor_t) -> UInt32)
    } else {
        try обработать("Darwin.mach_vm_range_flavor_t.rawValue(mach_vm_range_flavor_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4884(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.mach_vm_range_flavor_t.init(rawValue:UInt32)", { mach_vm_range_flavor_t(rawValue: $0) } as @Sendable (UInt32) -> mach_vm_range_flavor_t?)
    } else {
        try обработать("Darwin.mach_vm_range_flavor_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.mach_vm_range_flavor_t.rawValue(mach_vm_range_flavor_t)", { $0.rawValue } as @Sendable (mach_vm_range_flavor_t) -> UInt32)
    } else {
        try обработать("Darwin.mach_vm_range_flavor_t.rawValue(mach_vm_range_flavor_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4887(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.mach_vm_range_tag_t.MACH_VM_RANGE_DATA()", { mach_vm_range_tag_t.MACH_VM_RANGE_DATA } as @Sendable () -> mach_vm_range_tag_t)
    } else {
        try обработать("Darwin.mach_vm_range_tag_t.MACH_VM_RANGE_DATA()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.mach_vm_range_tag_t.rawValue(mach_vm_range_tag_t)", { $0.rawValue } as @Sendable (mach_vm_range_tag_t) -> UInt16)
    } else {
        try обработать("Darwin.mach_vm_range_tag_t.rawValue(mach_vm_range_tag_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4890(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.mach_vm_range_tag_t.init(rawValue:UInt16)", { mach_vm_range_tag_t(rawValue: $0) } as @Sendable (UInt16) -> mach_vm_range_tag_t?)
    } else {
        try обработать("Darwin.mach_vm_range_tag_t.init(rawValue:UInt16)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.mach_vm_range_tag_t.rawValue(mach_vm_range_tag_t)", { $0.rawValue } as @Sendable (mach_vm_range_tag_t) -> UInt16)
    } else {
        try обработать("Darwin.mach_vm_range_tag_t.rawValue(mach_vm_range_tag_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4893(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.malloc_zone_malloc_options_t.canonicalTag()", { malloc_zone_malloc_options_t.canonicalTag } as @Sendable () -> malloc_zone_malloc_options_t)
    } else {
        try обработать("Darwin.malloc_zone_malloc_options_t.canonicalTag()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.malloc_zone_malloc_options_t.rawValue(malloc_zone_malloc_options_t)", { $0.rawValue } as @Sendable (malloc_zone_malloc_options_t) -> UInt64)
    } else {
        try обработать("Darwin.malloc_zone_malloc_options_t.rawValue(malloc_zone_malloc_options_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4896(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.malloc_zone_malloc_options_t.init(rawValue:UInt64)", { malloc_zone_malloc_options_t(rawValue: $0) } as @Sendable (UInt64) -> malloc_zone_malloc_options_t)
    } else {
        try обработать("Darwin.malloc_zone_malloc_options_t.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.malloc_zone_malloc_options_t.rawValue(malloc_zone_malloc_options_t)", { $0.rawValue } as @Sendable (malloc_zone_malloc_options_t) -> UInt64)
    } else {
        try обработать("Darwin.malloc_zone_malloc_options_t.rawValue(malloc_zone_malloc_options_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4899(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.mpo_flags_t.MPO_CONNECTION_PORT()", { mpo_flags_t.MPO_CONNECTION_PORT } as @Sendable () -> mpo_flags_t)
    } else {
        try обработать("Darwin.mpo_flags_t.MPO_CONNECTION_PORT()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.mpo_flags_t.rawValue(mpo_flags_t)", { $0.rawValue } as @Sendable (mpo_flags_t) -> UInt32)
    } else {
        try обработать("Darwin.mpo_flags_t.rawValue(mpo_flags_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4902(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.mpo_flags_t.init(rawValue:UInt32)", { mpo_flags_t(rawValue: $0) } as @Sendable (UInt32) -> mpo_flags_t)
    } else {
        try обработать("Darwin.mpo_flags_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.mpo_flags_t.rawValue(mpo_flags_t)", { $0.rawValue } as @Sendable (mpo_flags_t) -> UInt32)
    } else {
        try обработать("Darwin.mpo_flags_t.rawValue(mpo_flags_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4905(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.os_security_config_t.guardObjects()", { os_security_config_t.guardObjects } as @Sendable () -> os_security_config_t)
    } else {
        try обработать("Darwin.os_security_config_t.guardObjects()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.os_security_config_t.rawValue(os_security_config_t)", { $0.rawValue } as @Sendable (os_security_config_t) -> UInt64)
    } else {
        try обработать("Darwin.os_security_config_t.rawValue(os_security_config_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4908(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.os_security_config_t.init(rawValue:UInt64)", { os_security_config_t(rawValue: $0) } as @Sendable (UInt64) -> os_security_config_t)
    } else {
        try обработать("Darwin.os_security_config_t.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.os_security_config_t.rawValue(os_security_config_t)", { $0.rawValue } as @Sendable (os_security_config_t) -> UInt64)
    } else {
        try обработать("Darwin.os_security_config_t.rawValue(os_security_config_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4911(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.panic_with_data_flags.PANIC_WITH_DATA_FLAGS_EXCLAVE_STACKSHOT()", { panic_with_data_flags.PANIC_WITH_DATA_FLAGS_EXCLAVE_STACKSHOT } as @Sendable () -> panic_with_data_flags)
    } else {
        try обработать("Darwin.panic_with_data_flags.PANIC_WITH_DATA_FLAGS_EXCLAVE_STACKSHOT()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.panic_with_data_flags.rawValue(panic_with_data_flags)", { $0.rawValue } as @Sendable (panic_with_data_flags) -> UInt32)
    } else {
        try обработать("Darwin.panic_with_data_flags.rawValue(panic_with_data_flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4914(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.panic_with_data_flags.init(rawValue:UInt32)", { panic_with_data_flags(rawValue: $0) } as @Sendable (UInt32) -> panic_with_data_flags)
    } else {
        try обработать("Darwin.panic_with_data_flags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.panic_with_data_flags.rawValue(panic_with_data_flags)", { $0.rawValue } as @Sendable (panic_with_data_flags) -> UInt32)
    } else {
        try обработать("Darwin.panic_with_data_flags.rawValue(panic_with_data_flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4917(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.virtual_memory_guard_exception_code_t.GUARD_EXC_COW_DEFEATURED_COPY_DENIED()", { virtual_memory_guard_exception_code_t.GUARD_EXC_COW_DEFEATURED_COPY_DENIED } as @Sendable () -> virtual_memory_guard_exception_code_t)
    } else {
        try обработать("Darwin.virtual_memory_guard_exception_code_t.GUARD_EXC_COW_DEFEATURED_COPY_DENIED()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.virtual_memory_guard_exception_code_t.rawValue(virtual_memory_guard_exception_code_t)", { $0.rawValue } as @Sendable (virtual_memory_guard_exception_code_t) -> UInt32)
    } else {
        try обработать("Darwin.virtual_memory_guard_exception_code_t.rawValue(virtual_memory_guard_exception_code_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4920(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.virtual_memory_guard_exception_code_t.init(rawValue:UInt32)", { virtual_memory_guard_exception_code_t(rawValue: $0) } as @Sendable (UInt32) -> virtual_memory_guard_exception_code_t?)
    } else {
        try обработать("Darwin.virtual_memory_guard_exception_code_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.virtual_memory_guard_exception_code_t.rawValue(virtual_memory_guard_exception_code_t)", { $0.rawValue } as @Sendable (virtual_memory_guard_exception_code_t) -> UInt32)
    } else {
        try обработать("Darwin.virtual_memory_guard_exception_code_t.rawValue(virtual_memory_guard_exception_code_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4923(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.vnode_verify_kind_t.VK_HASH_SHA3_256()", { vnode_verify_kind_t.VK_HASH_SHA3_256 } as @Sendable () -> vnode_verify_kind_t)
    } else {
        try обработать("Darwin.vnode_verify_kind_t.VK_HASH_SHA3_256()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.vnode_verify_kind_t.rawValue(vnode_verify_kind_t)", { $0.rawValue } as @Sendable (vnode_verify_kind_t) -> UInt32)
    } else {
        try обработать("Darwin.vnode_verify_kind_t.rawValue(vnode_verify_kind_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4926(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.vnode_verify_kind_t.init(rawValue:UInt32)", { vnode_verify_kind_t(rawValue: $0) } as @Sendable (UInt32) -> vnode_verify_kind_t)
    } else {
        try обработать("Darwin.vnode_verify_kind_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.vnode_verify_kind_t.rawValue(vnode_verify_kind_t)", { $0.rawValue } as @Sendable (vnode_verify_kind_t) -> UInt32)
    } else {
        try обработать("Darwin.vnode_verify_kind_t.rawValue(vnode_verify_kind_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
