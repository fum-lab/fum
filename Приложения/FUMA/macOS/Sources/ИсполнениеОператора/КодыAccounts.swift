// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Accounts
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыAccounts() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("Accounts.ACAccountCredentialRenewResult.rawValue(ACAccountCredentialRenewResult)", "Int", "{ $0.rawValue } as @Sendable (ACAccountCredentialRenewResult) -> Int", { $0.rawValue } as @Sendable (ACAccountCredentialRenewResult) -> Int)
    }
}
#endif
