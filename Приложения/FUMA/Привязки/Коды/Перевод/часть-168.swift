// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import ScreenTime
@MainActor func часть17622(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenTime.STWebHistory.ProfileIdentifier.init(rawValue:String)", { STWebHistory.ProfileIdentifier(rawValue: $0) } as @Sendable (String) -> STWebHistory.ProfileIdentifier)
    } else {
        try обработать("ScreenTime.STWebHistory.ProfileIdentifier.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ScreenTime.STWebHistory.ProfileIdentifier.rawValue(STWebHistory.ProfileIdentifier)", { $0.rawValue } as @Sendable (STWebHistory.ProfileIdentifier) -> String)
    } else {
        try обработать("ScreenTime.STWebHistory.ProfileIdentifier.rawValue(STWebHistory.ProfileIdentifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
