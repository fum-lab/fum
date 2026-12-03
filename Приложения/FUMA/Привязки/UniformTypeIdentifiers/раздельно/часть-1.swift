// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import Swift
@MainActor func часть1(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Swift.min<Int>(Int,Int)", { Swift.min($0, $1) } as @Sendable (Int, Int) -> Int)
    } else {
        try обработать("Swift.min<Int>(Int,Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
