// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import ldap
@MainActor func часть19566(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ldap.ldap_sync_refresh_t.init(rawValue:Int32)", { ldap_sync_refresh_t(rawValue: $0) } as @Sendable (Int32) -> ldap_sync_refresh_t)
    } else {
        try обработать("ldap.ldap_sync_refresh_t.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ldap.ldap_sync_refresh_t.rawValue(ldap_sync_refresh_t)", { $0.rawValue } as @Sendable (ldap_sync_refresh_t) -> Int32)
    } else {
        try обработать("ldap.ldap_sync_refresh_t.rawValue(ldap_sync_refresh_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19569(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ldap.passpolicyerror_enum.init(rawValue:UInt32)", { passpolicyerror_enum(rawValue: $0) } as @Sendable (UInt32) -> passpolicyerror_enum)
    } else {
        try обработать("ldap.passpolicyerror_enum.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ldap.passpolicyerror_enum.rawValue(passpolicyerror_enum)", { $0.rawValue } as @Sendable (passpolicyerror_enum) -> UInt32)
    } else {
        try обработать("ldap.passpolicyerror_enum.rawValue(passpolicyerror_enum)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
