// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import networkext
@MainActor func часть17175(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "networkext.ne_socket_attribution_t.init(rawValue:UInt32)", { ne_socket_attribution_t(rawValue: $0) } as @Sendable (UInt32) -> ne_socket_attribution_t)
    } else {
        try обработать("networkext.ne_socket_attribution_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "networkext.ne_socket_attribution_t.rawValue(ne_socket_attribution_t)", { $0.rawValue } as @Sendable (ne_socket_attribution_t) -> UInt32)
    } else {
        try обработать("networkext.ne_socket_attribution_t.rawValue(ne_socket_attribution_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
