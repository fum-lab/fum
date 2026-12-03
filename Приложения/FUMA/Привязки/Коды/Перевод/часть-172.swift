// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import ServiceManagement
@MainActor func часть17874(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ServiceManagement.SMAppService.Status.enabled()", { SMAppService.Status.enabled } as @Sendable () -> SMAppService.Status)
    } else {
        try обработать("ServiceManagement.SMAppService.Status.enabled()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ServiceManagement.SMAppService.Status.rawValue(SMAppService.Status)", { $0.rawValue } as @Sendable (SMAppService.Status) -> Int)
    } else {
        try обработать("ServiceManagement.SMAppService.Status.rawValue(SMAppService.Status)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17877(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ServiceManagement.SMAppService.Status.init(rawValue:Int)", { SMAppService.Status(rawValue: $0) } as @Sendable (Int) -> SMAppService.Status?)
    } else {
        try обработать("ServiceManagement.SMAppService.Status.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ServiceManagement.SMAppService.Status.rawValue(SMAppService.Status)", { $0.rawValue } as @Sendable (SMAppService.Status) -> Int)
    } else {
        try обработать("ServiceManagement.SMAppService.Status.rawValue(SMAppService.Status)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
