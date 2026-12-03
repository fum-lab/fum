// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import kcdata
@MainActor func часть13581(_ память: inout ПамятьAPI) throws {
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
@MainActor func часть13584(_ память: inout ПамятьAPI) throws {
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
