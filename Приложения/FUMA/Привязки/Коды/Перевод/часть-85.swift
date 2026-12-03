// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import Network
@MainActor func часть11214(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_parameters_attribution_t.developer()", { nw_parameters_attribution_t.developer } as @Sendable () -> nw_parameters_attribution_t)
    } else {
        try обработать("Network.nw_parameters_attribution_t.developer()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_parameters_attribution_t.rawValue(nw_parameters_attribution_t)", { $0.rawValue } as @Sendable (nw_parameters_attribution_t) -> UInt8)
    } else {
        try обработать("Network.nw_parameters_attribution_t.rawValue(nw_parameters_attribution_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть11217(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_parameters_attribution_t.init(rawValue:UInt8)", { nw_parameters_attribution_t(rawValue: $0) } as @Sendable (UInt8) -> nw_parameters_attribution_t?)
    } else {
        try обработать("Network.nw_parameters_attribution_t.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Network.nw_parameters_attribution_t.rawValue(nw_parameters_attribution_t)", { $0.rawValue } as @Sendable (nw_parameters_attribution_t) -> UInt8)
    } else {
        try обработать("Network.nw_parameters_attribution_t.rawValue(nw_parameters_attribution_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
