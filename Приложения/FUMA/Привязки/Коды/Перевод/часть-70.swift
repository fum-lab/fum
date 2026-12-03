// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Darwin
import Foundation
@MainActor func часть6174(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.ACTION.init(rawValue:UInt32)", { ACTION(rawValue: $0) } as @Sendable (UInt32) -> ACTION)
    } else {
        try обработать("Darwin.ACTION.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.ACTION.rawValue(ACTION)", { $0.rawValue } as @Sendable (ACTION) -> UInt32)
    } else {
        try обработать("Darwin.ACTION.rawValue(ACTION)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6177(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.BTreeKeyLimits.init(rawValue:UInt32)", { BTreeKeyLimits(rawValue: $0) } as @Sendable (UInt32) -> BTreeKeyLimits)
    } else {
        try обработать("Darwin.BTreeKeyLimits.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.BTreeKeyLimits.rawValue(BTreeKeyLimits)", { $0.rawValue } as @Sendable (BTreeKeyLimits) -> UInt32)
    } else {
        try обработать("Darwin.BTreeKeyLimits.rawValue(BTreeKeyLimits)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6180(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.MachErrorCode.aborted()", { MachErrorCode.aborted } as @Sendable () -> MachErrorCode)
    } else {
        try обработать("Darwin.MachErrorCode.aborted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.MachErrorCode.rawValue(MachErrorCode)", { $0.rawValue } as @Sendable (MachErrorCode) -> Int32)
    } else {
        try обработать("Darwin.MachErrorCode.rawValue(MachErrorCode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6183(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.MachErrorCode.init(rawValue:Int32)", { MachErrorCode(rawValue: $0) } as @Sendable (Int32) -> MachErrorCode?)
    } else {
        try обработать("Darwin.MachErrorCode.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.MachErrorCode.rawValue(MachErrorCode)", { $0.rawValue } as @Sendable (MachErrorCode) -> Int32)
    } else {
        try обработать("Darwin.MachErrorCode.rawValue(MachErrorCode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6186(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.NXByteOrder.init(rawValue:UInt32)", { NXByteOrder(rawValue: $0) } as @Sendable (UInt32) -> NXByteOrder)
    } else {
        try обработать("Darwin.NXByteOrder.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.NXByteOrder.rawValue(NXByteOrder)", { $0.rawValue } as @Sendable (NXByteOrder) -> UInt32)
    } else {
        try обработать("Darwin.NXByteOrder.rawValue(NXByteOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6189(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.VISIT.init(rawValue:UInt32)", { VISIT(rawValue: $0) } as @Sendable (UInt32) -> VISIT)
    } else {
        try обработать("Darwin.VISIT.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.VISIT.rawValue(VISIT)", { $0.rawValue } as @Sendable (VISIT) -> UInt32)
    } else {
        try обработать("Darwin.VISIT.rawValue(VISIT)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6192(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.acl_entry_id_t.init(rawValue:Int32)", { acl_entry_id_t(rawValue: $0) } as @Sendable (Int32) -> acl_entry_id_t)
    } else {
        try обработать("Darwin.acl_entry_id_t.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.acl_entry_id_t.rawValue(acl_entry_id_t)", { $0.rawValue } as @Sendable (acl_entry_id_t) -> Int32)
    } else {
        try обработать("Darwin.acl_entry_id_t.rawValue(acl_entry_id_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6195(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.acl_flag_t.init(rawValue:UInt32)", { acl_flag_t(rawValue: $0) } as @Sendable (UInt32) -> acl_flag_t)
    } else {
        try обработать("Darwin.acl_flag_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.acl_flag_t.rawValue(acl_flag_t)", { $0.rawValue } as @Sendable (acl_flag_t) -> UInt32)
    } else {
        try обработать("Darwin.acl_flag_t.rawValue(acl_flag_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6198(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.acl_perm_t.init(rawValue:UInt32)", { acl_perm_t(rawValue: $0) } as @Sendable (UInt32) -> acl_perm_t)
    } else {
        try обработать("Darwin.acl_perm_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.acl_perm_t.rawValue(acl_perm_t)", { $0.rawValue } as @Sendable (acl_perm_t) -> UInt32)
    } else {
        try обработать("Darwin.acl_perm_t.rawValue(acl_perm_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6201(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.acl_tag_t.init(rawValue:UInt32)", { acl_tag_t(rawValue: $0) } as @Sendable (UInt32) -> acl_tag_t)
    } else {
        try обработать("Darwin.acl_tag_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.acl_tag_t.rawValue(acl_tag_t)", { $0.rawValue } as @Sendable (acl_tag_t) -> UInt32)
    } else {
        try обработать("Darwin.acl_tag_t.rawValue(acl_tag_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6204(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.acl_type_t.init(rawValue:UInt32)", { acl_type_t(rawValue: $0) } as @Sendable (UInt32) -> acl_type_t)
    } else {
        try обработать("Darwin.acl_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.acl_type_t.rawValue(acl_type_t)", { $0.rawValue } as @Sendable (acl_type_t) -> UInt32)
    } else {
        try обработать("Darwin.acl_type_t.rawValue(acl_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6207(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.au_sdev_open_flags.init(rawValue:UInt32)", { au_sdev_open_flags(rawValue: $0) } as @Sendable (UInt32) -> au_sdev_open_flags)
    } else {
        try обработать("Darwin.au_sdev_open_flags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.au_sdev_open_flags.rawValue(au_sdev_open_flags)", { $0.rawValue } as @Sendable (au_sdev_open_flags) -> UInt32)
    } else {
        try обработать("Darwin.au_sdev_open_flags.rawValue(au_sdev_open_flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6210(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.audit_session_flags.init(rawValue:UInt32)", { audit_session_flags(rawValue: $0) } as @Sendable (UInt32) -> audit_session_flags)
    } else {
        try обработать("Darwin.audit_session_flags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.audit_session_flags.rawValue(audit_session_flags)", { $0.rawValue } as @Sendable (audit_session_flags) -> UInt32)
    } else {
        try обработать("Darwin.audit_session_flags.rawValue(audit_session_flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6213(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.cryptex_auth_type_t.init(rawValue:UInt32)", { cryptex_auth_type_t(rawValue: $0) } as @Sendable (UInt32) -> cryptex_auth_type_t)
    } else {
        try обработать("Darwin.cryptex_auth_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.cryptex_auth_type_t.rawValue(cryptex_auth_type_t)", { $0.rawValue } as @Sendable (cryptex_auth_type_t) -> UInt32)
    } else {
        try обработать("Darwin.cryptex_auth_type_t.rawValue(cryptex_auth_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6216(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.dot3Vendors.init(rawValue:UInt32)", { dot3Vendors(rawValue: $0) } as @Sendable (UInt32) -> dot3Vendors)
    } else {
        try обработать("Darwin.dot3Vendors.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.dot3Vendors.rawValue(dot3Vendors)", { $0.rawValue } as @Sendable (dot3Vendors) -> UInt32)
    } else {
        try обработать("Darwin.dot3Vendors.rawValue(dot3Vendors)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6219(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.filesec_property_t.init(rawValue:UInt32)", { filesec_property_t(rawValue: $0) } as @Sendable (UInt32) -> filesec_property_t)
    } else {
        try обработать("Darwin.filesec_property_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.filesec_property_t.rawValue(filesec_property_t)", { $0.rawValue } as @Sendable (filesec_property_t) -> UInt32)
    } else {
        try обработать("Darwin.filesec_property_t.rawValue(filesec_property_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6222(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.graftdmg_type_t.init(rawValue:UInt32)", { graftdmg_type_t(rawValue: $0) } as @Sendable (UInt32) -> graftdmg_type_t)
    } else {
        try обработать("Darwin.graftdmg_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.graftdmg_type_t.rawValue(graftdmg_type_t)", { $0.rawValue } as @Sendable (graftdmg_type_t) -> UInt32)
    } else {
        try обработать("Darwin.graftdmg_type_t.rawValue(graftdmg_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6225(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.mach_port_guard_exception_codes.init(rawValue:UInt32)", { mach_port_guard_exception_codes(rawValue: $0) } as @Sendable (UInt32) -> mach_port_guard_exception_codes)
    } else {
        try обработать("Darwin.mach_port_guard_exception_codes.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.mach_port_guard_exception_codes.rawValue(mach_port_guard_exception_codes)", { $0.rawValue } as @Sendable (mach_port_guard_exception_codes) -> UInt32)
    } else {
        try обработать("Darwin.mach_port_guard_exception_codes.rawValue(mach_port_guard_exception_codes)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6228(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6231(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6234(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6237(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6240(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6243(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.malloc_type_callsite_flags_v0_t.init(rawValue:UInt32)", { malloc_type_callsite_flags_v0_t(rawValue: $0) } as @Sendable (UInt32) -> malloc_type_callsite_flags_v0_t)
    } else {
        try обработать("Darwin.malloc_type_callsite_flags_v0_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.malloc_type_callsite_flags_v0_t.rawValue(malloc_type_callsite_flags_v0_t)", { $0.rawValue } as @Sendable (malloc_type_callsite_flags_v0_t) -> UInt32)
    } else {
        try обработать("Darwin.malloc_type_callsite_flags_v0_t.rawValue(malloc_type_callsite_flags_v0_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6246(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.malloc_type_kind_v0_t.init(rawValue:UInt32)", { malloc_type_kind_v0_t(rawValue: $0) } as @Sendable (UInt32) -> malloc_type_kind_v0_t)
    } else {
        try обработать("Darwin.malloc_type_kind_v0_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.malloc_type_kind_v0_t.rawValue(malloc_type_kind_v0_t)", { $0.rawValue } as @Sendable (malloc_type_kind_v0_t) -> UInt32)
    } else {
        try обработать("Darwin.malloc_type_kind_v0_t.rawValue(malloc_type_kind_v0_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6249(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6252(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6255(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6258(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6261(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.os_clockid_t.init(rawValue:UInt32)", { os_clockid_t(rawValue: $0) } as @Sendable (UInt32) -> os_clockid_t)
    } else {
        try обработать("Darwin.os_clockid_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.os_clockid_t.rawValue(os_clockid_t)", { $0.rawValue } as @Sendable (os_clockid_t) -> UInt32)
    } else {
        try обработать("Darwin.os_clockid_t.rawValue(os_clockid_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6264(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.os_cross_arch_t.init(rawValue:UInt32)", { os_cross_arch_t(rawValue: $0) } as @Sendable (UInt32) -> os_cross_arch_t)
    } else {
        try обработать("Darwin.os_cross_arch_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.os_cross_arch_t.rawValue(os_cross_arch_t)", { $0.rawValue } as @Sendable (os_cross_arch_t) -> UInt32)
    } else {
        try обработать("Darwin.os_cross_arch_t.rawValue(os_cross_arch_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6267(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6270(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6273(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6276(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6279(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.so_tracker_action.init(rawValue:UInt32)", { so_tracker_action(rawValue: $0) } as @Sendable (UInt32) -> so_tracker_action)
    } else {
        try обработать("Darwin.so_tracker_action.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.so_tracker_action.rawValue(so_tracker_action)", { $0.rawValue } as @Sendable (so_tracker_action) -> UInt32)
    } else {
        try обработать("Darwin.so_tracker_action.rawValue(so_tracker_action)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6282(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.so_tracker_attribute.init(rawValue:UInt32)", { so_tracker_attribute(rawValue: $0) } as @Sendable (UInt32) -> so_tracker_attribute)
    } else {
        try обработать("Darwin.so_tracker_attribute.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.so_tracker_attribute.rawValue(so_tracker_attribute)", { $0.rawValue } as @Sendable (so_tracker_attribute) -> UInt32)
    } else {
        try обработать("Darwin.so_tracker_attribute.rawValue(so_tracker_attribute)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6285(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.task_inspect_flavor.init(rawValue:UInt32)", { task_inspect_flavor(rawValue: $0) } as @Sendable (UInt32) -> task_inspect_flavor)
    } else {
        try обработать("Darwin.task_inspect_flavor.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.task_inspect_flavor.rawValue(task_inspect_flavor)", { $0.rawValue } as @Sendable (task_inspect_flavor) -> UInt32)
    } else {
        try обработать("Darwin.task_inspect_flavor.rawValue(task_inspect_flavor)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6288(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.task_latency_qos.init(rawValue:UInt32)", { task_latency_qos(rawValue: $0) } as @Sendable (UInt32) -> task_latency_qos)
    } else {
        try обработать("Darwin.task_latency_qos.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.task_latency_qos.rawValue(task_latency_qos)", { $0.rawValue } as @Sendable (task_latency_qos) -> UInt32)
    } else {
        try обработать("Darwin.task_latency_qos.rawValue(task_latency_qos)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6291(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.task_role.init(rawValue:Int32)", { task_role(rawValue: $0) } as @Sendable (Int32) -> task_role)
    } else {
        try обработать("Darwin.task_role.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.task_role.rawValue(task_role)", { $0.rawValue } as @Sendable (task_role) -> Int32)
    } else {
        try обработать("Darwin.task_role.rawValue(task_role)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6294(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.task_shared_region_stubs_t.init(rawValue:UInt8)", { task_shared_region_stubs_t(rawValue: $0) } as @Sendable (UInt8) -> task_shared_region_stubs_t)
    } else {
        try обработать("Darwin.task_shared_region_stubs_t.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.task_shared_region_stubs_t.rawValue(task_shared_region_stubs_t)", { $0.rawValue } as @Sendable (task_shared_region_stubs_t) -> UInt8)
    } else {
        try обработать("Darwin.task_shared_region_stubs_t.rawValue(task_shared_region_stubs_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6297(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.task_throughput_qos.init(rawValue:UInt32)", { task_throughput_qos(rawValue: $0) } as @Sendable (UInt32) -> task_throughput_qos)
    } else {
        try обработать("Darwin.task_throughput_qos.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.task_throughput_qos.rawValue(task_throughput_qos)", { $0.rawValue } as @Sendable (task_throughput_qos) -> UInt32)
    } else {
        try обработать("Darwin.task_throughput_qos.rawValue(task_throughput_qos)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6300(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.uio_rw.init(rawValue:UInt32)", { uio_rw(rawValue: $0) } as @Sendable (UInt32) -> uio_rw)
    } else {
        try обработать("Darwin.uio_rw.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.uio_rw.rawValue(uio_rw)", { $0.rawValue } as @Sendable (uio_rw) -> UInt32)
    } else {
        try обработать("Darwin.uio_rw.rawValue(uio_rw)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6303(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6306(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6309(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6312(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть6315(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.vtagtype.init(rawValue:UInt32)", { vtagtype(rawValue: $0) } as @Sendable (UInt32) -> vtagtype)
    } else {
        try обработать("Darwin.vtagtype.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.vtagtype.rawValue(vtagtype)", { $0.rawValue } as @Sendable (vtagtype) -> UInt32)
    } else {
        try обработать("Darwin.vtagtype.rawValue(vtagtype)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6318(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.vtype.init(rawValue:UInt32)", { vtype(rawValue: $0) } as @Sendable (UInt32) -> vtype)
    } else {
        try обработать("Darwin.vtype.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Darwin.vtype.rawValue(vtype)", { $0.rawValue } as @Sendable (vtype) -> UInt32)
    } else {
        try обработать("Darwin.vtype.rawValue(vtype)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
