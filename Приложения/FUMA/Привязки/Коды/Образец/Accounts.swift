// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Accounts
import Foundation

@MainActor func примерAccounts(_ значения: inout [String: String]) {
    значения["Accounts.ACAccountCredentialRenewResult.init(rawValue:Int)"] = String(ACAccountCredentialRenewResult.failed.rawValue as Int)
    значения["Accounts.ACErrorCode.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in ACErrorCode(rawValue: n).rawValue }
}
