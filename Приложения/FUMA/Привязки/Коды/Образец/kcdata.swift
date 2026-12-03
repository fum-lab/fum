// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import kcdata

@MainActor func примерkcdata(_ числа: inout [String: String]) {
    числа["kcdata.mte_info_cell_state_t.init(rawValue:UInt8)"] = String(mte_info_cell_state_t.MTE_INFO_STATE_ACTIVATING.rawValue as UInt8)
}
