// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import launch
@MainActor func часть17013(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "launch.launch_data_type_t.init(rawValue:UInt32)", { launch_data_type_t(rawValue: $0) } as @Sendable (UInt32) -> launch_data_type_t)
    } else {
        try обработать("launch.launch_data_type_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "launch.launch_data_type_t.rawValue(launch_data_type_t)", { $0.rawValue } as @Sendable (launch_data_type_t) -> UInt32)
    } else {
        try обработать("launch.launch_data_type_t.rawValue(launch_data_type_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
