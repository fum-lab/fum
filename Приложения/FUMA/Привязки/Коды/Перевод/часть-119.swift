// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import ManagedApp
@MainActor func часть11550(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ManagedApp.ManagedAppConfigurationDecodingErrorCode.init(rawValue:Int)", { ManagedAppConfigurationDecodingErrorCode(rawValue: $0) } as @Sendable (Int) -> ManagedAppConfigurationDecodingErrorCode?)
    } else {
        try обработать("ManagedApp.ManagedAppConfigurationDecodingErrorCode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ManagedApp.ManagedAppConfigurationDecodingErrorCode.rawValue(ManagedAppConfigurationDecodingErrorCode)", { $0.rawValue } as @Sendable (ManagedAppConfigurationDecodingErrorCode) -> Int)
    } else {
        try обработать("ManagedApp.ManagedAppConfigurationDecodingErrorCode.rawValue(ManagedAppConfigurationDecodingErrorCode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
