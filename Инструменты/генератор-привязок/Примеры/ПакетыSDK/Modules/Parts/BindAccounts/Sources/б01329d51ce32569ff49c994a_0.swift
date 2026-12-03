// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Accounts
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б01329d51ce32569ff49c994a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Accounts.ACAccountCredentialRenewResult.!=(ACAccountCredentialRenewResult,ACAccountCredentialRenewResult)", "Bool", "{ $0 != $1 } as @Sendable (ACAccountCredentialRenewResult, ACAccountCredentialRenewResult) -> Bool", { $0 != $1 } as @Sendable (ACAccountCredentialRenewResult, ACAccountCredentialRenewResult) -> Bool)
        добавить("Accounts.ACAccountCredentialRenewResult.failed()", "ACAccountCredentialRenewResult", "{ ACAccountCredentialRenewResult.failed } as @Sendable () -> ACAccountCredentialRenewResult", { ACAccountCredentialRenewResult.failed } as @Sendable () -> ACAccountCredentialRenewResult)
        добавить("Accounts.ACAccountCredentialRenewResult.hashValue(ACAccountCredentialRenewResult)", "Int", "{ $0.hashValue } as @Sendable (ACAccountCredentialRenewResult) -> Int", { $0.hashValue } as @Sendable (ACAccountCredentialRenewResult) -> Int)
        добавить("Accounts.ACAccountCredentialRenewResult.init(rawValue:Int)", "ACAccountCredentialRenewResult?", "{ ACAccountCredentialRenewResult(rawValue: $0) } as @Sendable (Int) -> ACAccountCredentialRenewResult?", { ACAccountCredentialRenewResult(rawValue: $0) } as @Sendable (Int) -> ACAccountCredentialRenewResult?)
        добавить("Accounts.ACAccountCredentialRenewResult.rejected()", "ACAccountCredentialRenewResult", "{ ACAccountCredentialRenewResult.rejected } as @Sendable () -> ACAccountCredentialRenewResult", { ACAccountCredentialRenewResult.rejected } as @Sendable () -> ACAccountCredentialRenewResult)
        добавить("Accounts.ACAccountCredentialRenewResult.renewed()", "ACAccountCredentialRenewResult", "{ ACAccountCredentialRenewResult.renewed } as @Sendable () -> ACAccountCredentialRenewResult", { ACAccountCredentialRenewResult.renewed } as @Sendable () -> ACAccountCredentialRenewResult)
        добавить("Accounts.ACErrorAccessDeniedByProtectionPolicy() get", "ACErrorCode", "{ Accounts.ACErrorAccessDeniedByProtectionPolicy } as @Sendable () -> ACErrorCode", { Accounts.ACErrorAccessDeniedByProtectionPolicy } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorAccessInfoInvalid() get", "ACErrorCode", "{ Accounts.ACErrorAccessInfoInvalid } as @Sendable () -> ACErrorCode", { Accounts.ACErrorAccessInfoInvalid } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorAccountAlreadyExists() get", "ACErrorCode", "{ Accounts.ACErrorAccountAlreadyExists } as @Sendable () -> ACErrorCode", { Accounts.ACErrorAccountAlreadyExists } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorAccountAuthenticationFailed() get", "ACErrorCode", "{ Accounts.ACErrorAccountAuthenticationFailed } as @Sendable () -> ACErrorCode", { Accounts.ACErrorAccountAuthenticationFailed } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorAccountMissingRequiredProperty() get", "ACErrorCode", "{ Accounts.ACErrorAccountMissingRequiredProperty } as @Sendable () -> ACErrorCode", { Accounts.ACErrorAccountMissingRequiredProperty } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorAccountNotFound() get", "ACErrorCode", "{ Accounts.ACErrorAccountNotFound } as @Sendable () -> ACErrorCode", { Accounts.ACErrorAccountNotFound } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorAccountTypeInvalid() get", "ACErrorCode", "{ Accounts.ACErrorAccountTypeInvalid } as @Sendable () -> ACErrorCode", { Accounts.ACErrorAccountTypeInvalid } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorClientPermissionDenied() get", "ACErrorCode", "{ Accounts.ACErrorClientPermissionDenied } as @Sendable () -> ACErrorCode", { Accounts.ACErrorClientPermissionDenied } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorCode.!=(ACErrorCode,ACErrorCode)", "Bool", "{ $0 != $1 } as @Sendable (ACErrorCode, ACErrorCode) -> Bool", { $0 != $1 } as @Sendable (ACErrorCode, ACErrorCode) -> Bool)
        добавить("Accounts.ACErrorCode.hashValue(ACErrorCode)", "Int", "{ $0.hashValue } as @Sendable (ACErrorCode) -> Int", { $0.hashValue } as @Sendable (ACErrorCode) -> Int)
        добавить("Accounts.ACErrorCode.init(UInt32)", "ACErrorCode", "{ ACErrorCode($0) } as @Sendable (UInt32) -> ACErrorCode", { ACErrorCode($0) } as @Sendable (UInt32) -> ACErrorCode)
        добавить("Accounts.ACErrorCode.init(rawValue:UInt32)", "ACErrorCode", "{ ACErrorCode(rawValue: $0) } as @Sendable (UInt32) -> ACErrorCode", { ACErrorCode(rawValue: $0) } as @Sendable (UInt32) -> ACErrorCode)
        добавить("Accounts.ACErrorCode.rawValue(ACErrorCode)", "UInt32", "{ $0.rawValue } as @Sendable (ACErrorCode) -> UInt32", { $0.rawValue } as @Sendable (ACErrorCode) -> UInt32)
        добавить("Accounts.ACErrorCoreDataSaveFailed() get", "ACErrorCode", "{ Accounts.ACErrorCoreDataSaveFailed } as @Sendable () -> ACErrorCode", { Accounts.ACErrorCoreDataSaveFailed } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorCredentialItemNotExpired() get", "ACErrorCode", "{ Accounts.ACErrorCredentialItemNotExpired } as @Sendable () -> ACErrorCode", { Accounts.ACErrorCredentialItemNotExpired } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorCredentialItemNotFound() get", "ACErrorCode", "{ Accounts.ACErrorCredentialItemNotFound } as @Sendable () -> ACErrorCode", { Accounts.ACErrorCredentialItemNotFound } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorCredentialNotFound() get", "ACErrorCode", "{ Accounts.ACErrorCredentialNotFound } as @Sendable () -> ACErrorCode", { Accounts.ACErrorCredentialNotFound } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorDeniedByPlugin() get", "ACErrorCode", "{ Accounts.ACErrorDeniedByPlugin } as @Sendable () -> ACErrorCode", { Accounts.ACErrorDeniedByPlugin } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorDomain() get", "String", "{ Accounts.ACErrorDomain } as @Sendable () -> String", { Accounts.ACErrorDomain } as @Sendable () -> String)
        добавить("Accounts.ACErrorFailedSerializingAccountInfo() get", "ACErrorCode", "{ Accounts.ACErrorFailedSerializingAccountInfo } as @Sendable () -> ACErrorCode", { Accounts.ACErrorFailedSerializingAccountInfo } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorFetchCredentialFailed() get", "ACErrorCode", "{ Accounts.ACErrorFetchCredentialFailed } as @Sendable () -> ACErrorCode", { Accounts.ACErrorFetchCredentialFailed } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorInvalidClientBundleID() get", "ACErrorCode", "{ Accounts.ACErrorInvalidClientBundleID } as @Sendable () -> ACErrorCode", { Accounts.ACErrorInvalidClientBundleID } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorInvalidCommand() get", "ACErrorCode", "{ Accounts.ACErrorInvalidCommand } as @Sendable () -> ACErrorCode", { Accounts.ACErrorInvalidCommand } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorMissingTransportMessageID() get", "ACErrorCode", "{ Accounts.ACErrorMissingTransportMessageID } as @Sendable () -> ACErrorCode", { Accounts.ACErrorMissingTransportMessageID } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorPermissionDenied() get", "ACErrorCode", "{ Accounts.ACErrorPermissionDenied } as @Sendable () -> ACErrorCode", { Accounts.ACErrorPermissionDenied } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorRemoveCredentialFailed() get", "ACErrorCode", "{ Accounts.ACErrorRemoveCredentialFailed } as @Sendable () -> ACErrorCode", { Accounts.ACErrorRemoveCredentialFailed } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorStoreCredentialFailed() get", "ACErrorCode", "{ Accounts.ACErrorStoreCredentialFailed } as @Sendable () -> ACErrorCode", { Accounts.ACErrorStoreCredentialFailed } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorUnknown() get", "ACErrorCode", "{ Accounts.ACErrorUnknown } as @Sendable () -> ACErrorCode", { Accounts.ACErrorUnknown } as @Sendable () -> ACErrorCode)
        добавить("Accounts.ACErrorUpdatingNonexistentAccount() get", "ACErrorCode", "{ Accounts.ACErrorUpdatingNonexistentAccount } as @Sendable () -> ACErrorCode", { Accounts.ACErrorUpdatingNonexistentAccount } as @Sendable () -> ACErrorCode)
    }
}
#endif
