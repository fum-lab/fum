// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import kcdata

@MainActor func примерkcdata(_ числа: inout [String: String]) {
    числа["kcdata.KCDATA_SUBTYPE_TYPES.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in KCDATA_SUBTYPE_TYPES(rawValue: n).rawValue }
    числа["kcdata.coalition_flags.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in coalition_flags(rawValue: n).rawValue }
    числа["kcdata.dyld_shared_cache_flags.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in dyld_shared_cache_flags(rawValue: n).rawValue }
    числа["kcdata.exclave_addressspace_flags.init(rawValue:UInt64)"] = подобрать { (n: UInt64) -> UInt64? in exclave_addressspace_flags(rawValue: n).rawValue }
    числа["kcdata.exclave_ipcstackentry_flags.init(rawValue:UInt64)"] = подобрать { (n: UInt64) -> UInt64? in exclave_ipcstackentry_flags(rawValue: n).rawValue }
    числа["kcdata.exclave_scresult_flags.init(rawValue:UInt64)"] = подобрать { (n: UInt64) -> UInt64? in exclave_scresult_flags(rawValue: n).rawValue }
    числа["kcdata.exclave_textlayout_flags.init(rawValue:UInt64)"] = подобрать { (n: UInt64) -> UInt64? in exclave_textlayout_flags(rawValue: n).rawValue }
    числа["kcdata.mis_compressor_mode.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in mis_compressor_mode(rawValue: n).rawValue }
    числа["kcdata.mte_info_cell_state_t.init(rawValue:UInt8)"] = String(mte_info_cell_state_t.MTE_INFO_STATE_ACTIVATING.rawValue as UInt8)
    числа["kcdata.task_exec_flags.init(rawValue:UInt64)"] = подобрать { (n: UInt64) -> UInt64? in task_exec_flags(rawValue: n).rawValue }
    числа["kcdata.task_snapshot_flags.init(rawValue:UInt)"] = подобрать { (n: UInt) -> UInt? in task_snapshot_flags(rawValue: n).rawValue }
    числа["kcdata.task_transition_type.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in task_transition_type(rawValue: n).rawValue }
    числа["kcdata.thread_exclaves_flags.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in thread_exclaves_flags(rawValue: n).rawValue }
    числа["kcdata.thread_group_flags.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in thread_group_flags(rawValue: n).rawValue }
    числа["kcdata.thread_snapshot_flags.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in thread_snapshot_flags(rawValue: n).rawValue }
}
