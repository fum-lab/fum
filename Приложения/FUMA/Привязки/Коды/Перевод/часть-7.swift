// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Accounts
import Foundation
@MainActor func часть750(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accounts.ACAccountCredentialRenewResult.failed()", { ACAccountCredentialRenewResult.failed } as @Sendable () -> ACAccountCredentialRenewResult)
    } else {
        try обработать("Accounts.ACAccountCredentialRenewResult.failed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accounts.ACAccountCredentialRenewResult.rawValue(ACAccountCredentialRenewResult)", { $0.rawValue } as @Sendable (ACAccountCredentialRenewResult) -> Int)
    } else {
        try обработать("Accounts.ACAccountCredentialRenewResult.rawValue(ACAccountCredentialRenewResult)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть753(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accounts.ACAccountCredentialRenewResult.init(rawValue:Int)", { ACAccountCredentialRenewResult(rawValue: $0) } as @Sendable (Int) -> ACAccountCredentialRenewResult?)
    } else {
        try обработать("Accounts.ACAccountCredentialRenewResult.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accounts.ACAccountCredentialRenewResult.rawValue(ACAccountCredentialRenewResult)", { $0.rawValue } as @Sendable (ACAccountCredentialRenewResult) -> Int)
    } else {
        try обработать("Accounts.ACAccountCredentialRenewResult.rawValue(ACAccountCredentialRenewResult)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
