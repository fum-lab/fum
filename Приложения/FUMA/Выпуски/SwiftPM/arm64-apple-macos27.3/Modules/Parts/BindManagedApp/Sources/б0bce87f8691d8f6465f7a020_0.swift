// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ManagedApp

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0bce87f8691d8f6465f7a020_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ManagedApp.ManagedAppCertificatesProvider.init()", "ManagedAppCertificatesProvider", "{ ManagedAppCertificatesProvider() } as @MainActor @Sendable () -> ManagedAppCertificatesProvider", { ManagedAppCertificatesProvider() } as @MainActor @Sendable () -> ManagedAppCertificatesProvider, главныйАктор: true)
        добавить("ManagedApp.ManagedAppConfigurationDecodingErrorCode.!=(ManagedAppConfigurationDecodingErrorCode,ManagedAppConfigurationDecodingErrorCode)", "Bool", "{ $0 != $1 } as @Sendable (ManagedAppConfigurationDecodingErrorCode, ManagedAppConfigurationDecodingErrorCode) -> Bool", { $0 != $1 } as @Sendable (ManagedAppConfigurationDecodingErrorCode, ManagedAppConfigurationDecodingErrorCode) -> Bool)
        добавить("ManagedApp.ManagedAppConfigurationDecodingErrorCode.dataCorrupted()", "Int", "{ ManagedAppConfigurationDecodingErrorCode.dataCorrupted } as @Sendable () -> Int", { ManagedAppConfigurationDecodingErrorCode.dataCorrupted } as @Sendable () -> Int)
        добавить("ManagedApp.ManagedAppConfigurationDecodingErrorCode.firstReserved()", "Int", "{ ManagedAppConfigurationDecodingErrorCode.firstReserved } as @Sendable () -> Int", { ManagedAppConfigurationDecodingErrorCode.firstReserved } as @Sendable () -> Int)
        добавить("ManagedApp.ManagedAppConfigurationDecodingErrorCode.generic()", "Int", "{ ManagedAppConfigurationDecodingErrorCode.generic } as @Sendable () -> Int", { ManagedAppConfigurationDecodingErrorCode.generic } as @Sendable () -> Int)
        добавить("ManagedApp.ManagedAppConfigurationDecodingErrorCode.hashValue(ManagedAppConfigurationDecodingErrorCode)", "Int", "{ $0.hashValue } as @Sendable (ManagedAppConfigurationDecodingErrorCode) -> Int", { $0.hashValue } as @Sendable (ManagedAppConfigurationDecodingErrorCode) -> Int)
        добавить("ManagedApp.ManagedAppConfigurationDecodingErrorCode.init(rawValue:Int)", "ManagedAppConfigurationDecodingErrorCode?", "{ ManagedAppConfigurationDecodingErrorCode(rawValue: $0) } as @Sendable (Int) -> ManagedAppConfigurationDecodingErrorCode?", { ManagedAppConfigurationDecodingErrorCode(rawValue: $0) } as @Sendable (Int) -> ManagedAppConfigurationDecodingErrorCode?)
        добавить("ManagedApp.ManagedAppConfigurationDecodingErrorCode.keyNotFound()", "Int", "{ ManagedAppConfigurationDecodingErrorCode.keyNotFound } as @Sendable () -> Int", { ManagedAppConfigurationDecodingErrorCode.keyNotFound } as @Sendable () -> Int)
        добавить("ManagedApp.ManagedAppConfigurationDecodingErrorCode.rawValue(ManagedAppConfigurationDecodingErrorCode)", "Int", "{ $0.rawValue } as @Sendable (ManagedAppConfigurationDecodingErrorCode) -> Int", { $0.rawValue } as @Sendable (ManagedAppConfigurationDecodingErrorCode) -> Int)
        добавить("ManagedApp.ManagedAppConfigurationDecodingErrorCode.timeout()", "Int", "{ ManagedAppConfigurationDecodingErrorCode.timeout } as @Sendable () -> Int", { ManagedAppConfigurationDecodingErrorCode.timeout } as @Sendable () -> Int)
        добавить("ManagedApp.ManagedAppConfigurationDecodingErrorCode.typeMismatch()", "Int", "{ ManagedAppConfigurationDecodingErrorCode.typeMismatch } as @Sendable () -> Int", { ManagedAppConfigurationDecodingErrorCode.typeMismatch } as @Sendable () -> Int)
        добавить("ManagedApp.ManagedAppConfigurationDecodingErrorCode.valueNotFound()", "Int", "{ ManagedAppConfigurationDecodingErrorCode.valueNotFound } as @Sendable () -> Int", { ManagedAppConfigurationDecodingErrorCode.valueNotFound } as @Sendable () -> Int)
        добавить("ManagedApp.ManagedAppConfigurationProvider.init()", "ManagedAppConfigurationProvider", "{ ManagedAppConfigurationProvider() } as @MainActor @Sendable () -> ManagedAppConfigurationProvider", { ManagedAppConfigurationProvider() } as @MainActor @Sendable () -> ManagedAppConfigurationProvider, главныйАктор: true)
        добавить("ManagedApp.ManagedAppError.!=(ManagedAppError,ManagedAppError)", "Bool", "{ $0 != $1 } as @Sendable (ManagedAppError, ManagedAppError) -> Bool", { $0 != $1 } as @Sendable (ManagedAppError, ManagedAppError) -> Bool)
        добавить("ManagedApp.ManagedAppError.==(ManagedAppError,ManagedAppError)", "Bool", "{ $0 == $1 } as @Sendable (ManagedAppError, ManagedAppError) -> Bool", { $0 == $1 } as @Sendable (ManagedAppError, ManagedAppError) -> Bool)
        добавить("ManagedApp.ManagedAppError.errorDescription(ManagedAppError)", "String?", "{ $0.errorDescription } as @Sendable (ManagedAppError) -> String?", { $0.errorDescription } as @Sendable (ManagedAppError) -> String?)
        добавить("ManagedApp.ManagedAppError.failureReason(ManagedAppError)", "String?", "{ $0.failureReason } as @Sendable (ManagedAppError) -> String?", { $0.failureReason } as @Sendable (ManagedAppError) -> String?)
        добавить("ManagedApp.ManagedAppError.hashValue(ManagedAppError)", "Int", "{ $0.hashValue } as @Sendable (ManagedAppError) -> Int", { $0.hashValue } as @Sendable (ManagedAppError) -> Int)
        добавить("ManagedApp.ManagedAppError.helpAnchor(ManagedAppError)", "String?", "{ $0.helpAnchor } as @Sendable (ManagedAppError) -> String?", { $0.helpAnchor } as @Sendable (ManagedAppError) -> String?)
        добавить("ManagedApp.ManagedAppError.internalError()", "ManagedAppError", "{ ManagedAppError.internalError } as @Sendable () -> ManagedAppError", { ManagedAppError.internalError } as @Sendable () -> ManagedAppError)
        добавить("ManagedApp.ManagedAppError.invalidIdentifier()", "ManagedAppError", "{ ManagedAppError.invalidIdentifier } as @Sendable () -> ManagedAppError", { ManagedAppError.invalidIdentifier } as @Sendable () -> ManagedAppError)
        добавить("ManagedApp.ManagedAppError.localizedDescription(ManagedAppError)", "String", "{ $0.localizedDescription } as @Sendable (ManagedAppError) -> String", { $0.localizedDescription } as @Sendable (ManagedAppError) -> String)
        добавить("ManagedApp.ManagedAppError.recoverySuggestion(ManagedAppError)", "String?", "{ $0.recoverySuggestion } as @Sendable (ManagedAppError) -> String?", { $0.recoverySuggestion } as @Sendable (ManagedAppError) -> String?)
        добавить("ManagedApp.ManagedAppError.serverError()", "ManagedAppError", "{ ManagedAppError.serverError } as @Sendable () -> ManagedAppError", { ManagedAppError.serverError } as @Sendable () -> ManagedAppError)
        добавить("ManagedApp.ManagedAppIdentitiesProvider.init()", "ManagedAppIdentitiesProvider", "{ ManagedAppIdentitiesProvider() } as @MainActor @Sendable () -> ManagedAppIdentitiesProvider", { ManagedAppIdentitiesProvider() } as @MainActor @Sendable () -> ManagedAppIdentitiesProvider, главныйАктор: true)
        добавить("ManagedApp.ManagedAppPasswordsProvider.init()", "ManagedAppPasswordsProvider", "{ ManagedAppPasswordsProvider() } as @MainActor @Sendable () -> ManagedAppPasswordsProvider", { ManagedAppPasswordsProvider() } as @MainActor @Sendable () -> ManagedAppPasswordsProvider, главныйАктор: true)
    }
}
#endif
