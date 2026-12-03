// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import ldap

@MainActor func примерldap(_ значения: inout [String: String]) {
    значения["ldap.ldap_sync_refresh_t.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in ldap_sync_refresh_t(rawValue: n).rawValue }
    значения["ldap.passpolicyerror_enum.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in passpolicyerror_enum(rawValue: n).rawValue }
}
