// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import kcdata
@MainActor func часть16965(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.KCDATA_SUBTYPE_TYPES.init(rawValue:UInt32)", { KCDATA_SUBTYPE_TYPES(rawValue: $0) } as @Sendable (UInt32) -> KCDATA_SUBTYPE_TYPES)
    } else {
        try обработать("kcdata.KCDATA_SUBTYPE_TYPES.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.KCDATA_SUBTYPE_TYPES.rawValue(KCDATA_SUBTYPE_TYPES)", { $0.rawValue } as @Sendable (KCDATA_SUBTYPE_TYPES) -> UInt32)
    } else {
        try обработать("kcdata.KCDATA_SUBTYPE_TYPES.rawValue(KCDATA_SUBTYPE_TYPES)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16968(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.coalition_flags.init(rawValue:UInt32)", { coalition_flags(rawValue: $0) } as @Sendable (UInt32) -> coalition_flags)
    } else {
        try обработать("kcdata.coalition_flags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.coalition_flags.rawValue(coalition_flags)", { $0.rawValue } as @Sendable (coalition_flags) -> UInt32)
    } else {
        try обработать("kcdata.coalition_flags.rawValue(coalition_flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16971(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.dyld_shared_cache_flags.init(rawValue:UInt32)", { dyld_shared_cache_flags(rawValue: $0) } as @Sendable (UInt32) -> dyld_shared_cache_flags)
    } else {
        try обработать("kcdata.dyld_shared_cache_flags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.dyld_shared_cache_flags.rawValue(dyld_shared_cache_flags)", { $0.rawValue } as @Sendable (dyld_shared_cache_flags) -> UInt32)
    } else {
        try обработать("kcdata.dyld_shared_cache_flags.rawValue(dyld_shared_cache_flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16974(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.exclave_addressspace_flags.init(rawValue:UInt64)", { exclave_addressspace_flags(rawValue: $0) } as @Sendable (UInt64) -> exclave_addressspace_flags)
    } else {
        try обработать("kcdata.exclave_addressspace_flags.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.exclave_addressspace_flags.rawValue(exclave_addressspace_flags)", { $0.rawValue } as @Sendable (exclave_addressspace_flags) -> UInt64)
    } else {
        try обработать("kcdata.exclave_addressspace_flags.rawValue(exclave_addressspace_flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16977(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.exclave_ipcstackentry_flags.init(rawValue:UInt64)", { exclave_ipcstackentry_flags(rawValue: $0) } as @Sendable (UInt64) -> exclave_ipcstackentry_flags)
    } else {
        try обработать("kcdata.exclave_ipcstackentry_flags.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.exclave_ipcstackentry_flags.rawValue(exclave_ipcstackentry_flags)", { $0.rawValue } as @Sendable (exclave_ipcstackentry_flags) -> UInt64)
    } else {
        try обработать("kcdata.exclave_ipcstackentry_flags.rawValue(exclave_ipcstackentry_flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16980(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.exclave_scresult_flags.init(rawValue:UInt64)", { exclave_scresult_flags(rawValue: $0) } as @Sendable (UInt64) -> exclave_scresult_flags)
    } else {
        try обработать("kcdata.exclave_scresult_flags.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.exclave_scresult_flags.rawValue(exclave_scresult_flags)", { $0.rawValue } as @Sendable (exclave_scresult_flags) -> UInt64)
    } else {
        try обработать("kcdata.exclave_scresult_flags.rawValue(exclave_scresult_flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16983(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.exclave_textlayout_flags.init(rawValue:UInt64)", { exclave_textlayout_flags(rawValue: $0) } as @Sendable (UInt64) -> exclave_textlayout_flags)
    } else {
        try обработать("kcdata.exclave_textlayout_flags.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.exclave_textlayout_flags.rawValue(exclave_textlayout_flags)", { $0.rawValue } as @Sendable (exclave_textlayout_flags) -> UInt64)
    } else {
        try обработать("kcdata.exclave_textlayout_flags.rawValue(exclave_textlayout_flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16986(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.mis_compressor_mode.init(rawValue:UInt32)", { mis_compressor_mode(rawValue: $0) } as @Sendable (UInt32) -> mis_compressor_mode)
    } else {
        try обработать("kcdata.mis_compressor_mode.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.mis_compressor_mode.rawValue(mis_compressor_mode)", { $0.rawValue } as @Sendable (mis_compressor_mode) -> UInt32)
    } else {
        try обработать("kcdata.mis_compressor_mode.rawValue(mis_compressor_mode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16989(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.mte_info_cell_state_t.MTE_INFO_STATE_ACTIVATING()", { mte_info_cell_state_t.MTE_INFO_STATE_ACTIVATING } as @Sendable () -> mte_info_cell_state_t)
    } else {
        try обработать("kcdata.mte_info_cell_state_t.MTE_INFO_STATE_ACTIVATING()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.mte_info_cell_state_t.rawValue(mte_info_cell_state_t)", { $0.rawValue } as @Sendable (mte_info_cell_state_t) -> UInt8)
    } else {
        try обработать("kcdata.mte_info_cell_state_t.rawValue(mte_info_cell_state_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16992(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.mte_info_cell_state_t.init(rawValue:UInt8)", { mte_info_cell_state_t(rawValue: $0) } as @Sendable (UInt8) -> mte_info_cell_state_t?)
    } else {
        try обработать("kcdata.mte_info_cell_state_t.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.mte_info_cell_state_t.rawValue(mte_info_cell_state_t)", { $0.rawValue } as @Sendable (mte_info_cell_state_t) -> UInt8)
    } else {
        try обработать("kcdata.mte_info_cell_state_t.rawValue(mte_info_cell_state_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16995(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.task_exec_flags.init(rawValue:UInt64)", { task_exec_flags(rawValue: $0) } as @Sendable (UInt64) -> task_exec_flags)
    } else {
        try обработать("kcdata.task_exec_flags.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.task_exec_flags.rawValue(task_exec_flags)", { $0.rawValue } as @Sendable (task_exec_flags) -> UInt64)
    } else {
        try обработать("kcdata.task_exec_flags.rawValue(task_exec_flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16998(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.task_snapshot_flags.init(rawValue:UInt)", { task_snapshot_flags(rawValue: $0) } as @Sendable (UInt) -> task_snapshot_flags)
    } else {
        try обработать("kcdata.task_snapshot_flags.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.task_snapshot_flags.rawValue(task_snapshot_flags)", { $0.rawValue } as @Sendable (task_snapshot_flags) -> UInt)
    } else {
        try обработать("kcdata.task_snapshot_flags.rawValue(task_snapshot_flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17001(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.task_transition_type.init(rawValue:UInt32)", { task_transition_type(rawValue: $0) } as @Sendable (UInt32) -> task_transition_type)
    } else {
        try обработать("kcdata.task_transition_type.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.task_transition_type.rawValue(task_transition_type)", { $0.rawValue } as @Sendable (task_transition_type) -> UInt32)
    } else {
        try обработать("kcdata.task_transition_type.rawValue(task_transition_type)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17004(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.thread_exclaves_flags.init(rawValue:UInt32)", { thread_exclaves_flags(rawValue: $0) } as @Sendable (UInt32) -> thread_exclaves_flags)
    } else {
        try обработать("kcdata.thread_exclaves_flags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.thread_exclaves_flags.rawValue(thread_exclaves_flags)", { $0.rawValue } as @Sendable (thread_exclaves_flags) -> UInt32)
    } else {
        try обработать("kcdata.thread_exclaves_flags.rawValue(thread_exclaves_flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17007(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.thread_group_flags.init(rawValue:UInt32)", { thread_group_flags(rawValue: $0) } as @Sendable (UInt32) -> thread_group_flags)
    } else {
        try обработать("kcdata.thread_group_flags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.thread_group_flags.rawValue(thread_group_flags)", { $0.rawValue } as @Sendable (thread_group_flags) -> UInt32)
    } else {
        try обработать("kcdata.thread_group_flags.rawValue(thread_group_flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17010(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.thread_snapshot_flags.init(rawValue:UInt32)", { thread_snapshot_flags(rawValue: $0) } as @Sendable (UInt32) -> thread_snapshot_flags)
    } else {
        try обработать("kcdata.thread_snapshot_flags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "kcdata.thread_snapshot_flags.rawValue(thread_snapshot_flags)", { $0.rawValue } as @Sendable (thread_snapshot_flags) -> UInt32)
    } else {
        try обработать("kcdata.thread_snapshot_flags.rawValue(thread_snapshot_flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
