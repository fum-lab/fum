// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import FamilyControls
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б571fd0aa2ed1815011b6498a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FamilyControls.FamilyControlsError.!=(FamilyControlsError,FamilyControlsError)", "Bool", "{ $0 != $1 } as @Sendable (FamilyControlsError, FamilyControlsError) -> Bool", { $0 != $1 } as @Sendable (FamilyControlsError, FamilyControlsError) -> Bool)
        добавить("FamilyControls.FamilyControlsError.authenticationMethodUnavailable()", "FamilyControlsError", "{ FamilyControlsError.authenticationMethodUnavailable } as @Sendable () -> FamilyControlsError", { FamilyControlsError.authenticationMethodUnavailable } as @Sendable () -> FamilyControlsError)
        добавить("FamilyControls.FamilyControlsError.authorizationCanceled()", "FamilyControlsError", "{ FamilyControlsError.authorizationCanceled } as @Sendable () -> FamilyControlsError", { FamilyControlsError.authorizationCanceled } as @Sendable () -> FamilyControlsError)
        добавить("FamilyControls.FamilyControlsError.authorizationConflict()", "FamilyControlsError", "{ FamilyControlsError.authorizationConflict } as @Sendable () -> FamilyControlsError", { FamilyControlsError.authorizationConflict } as @Sendable () -> FamilyControlsError)
        добавить("FamilyControls.FamilyControlsError.errorCode(FamilyControlsError)", "Int", "{ $0.errorCode } as @Sendable (FamilyControlsError) -> Int", { $0.errorCode } as @Sendable (FamilyControlsError) -> Int)
        добавить("FamilyControls.FamilyControlsError.errorDescription(FamilyControlsError)", "String?", "{ $0.errorDescription } as @Sendable (FamilyControlsError) -> String?", { $0.errorDescription } as @Sendable (FamilyControlsError) -> String?)
        добавить("FamilyControls.FamilyControlsError.errorDomain()", "String", "{ FamilyControlsError.errorDomain } as @Sendable () -> String", { FamilyControlsError.errorDomain } as @Sendable () -> String)
        добавить("FamilyControls.FamilyControlsError.failureReason(FamilyControlsError)", "String?", "{ $0.failureReason } as @Sendable (FamilyControlsError) -> String?", { $0.failureReason } as @Sendable (FamilyControlsError) -> String?)
        добавить("FamilyControls.FamilyControlsError.hashValue(FamilyControlsError)", "Int", "{ $0.hashValue } as @Sendable (FamilyControlsError) -> Int", { $0.hashValue } as @Sendable (FamilyControlsError) -> Int)
        добавить("FamilyControls.FamilyControlsError.helpAnchor(FamilyControlsError)", "String?", "{ $0.helpAnchor } as @Sendable (FamilyControlsError) -> String?", { $0.helpAnchor } as @Sendable (FamilyControlsError) -> String?)
        добавить("FamilyControls.FamilyControlsError.init(rawValue:Int)", "FamilyControlsError?", "{ FamilyControlsError(rawValue: $0) } as @Sendable (Int) -> FamilyControlsError?", { FamilyControlsError(rawValue: $0) } as @Sendable (Int) -> FamilyControlsError?)
        добавить("FamilyControls.FamilyControlsError.invalidAccountType()", "FamilyControlsError", "{ FamilyControlsError.invalidAccountType } as @Sendable () -> FamilyControlsError", { FamilyControlsError.invalidAccountType } as @Sendable () -> FamilyControlsError)
        добавить("FamilyControls.FamilyControlsError.invalidArgument()", "FamilyControlsError", "{ FamilyControlsError.invalidArgument } as @Sendable () -> FamilyControlsError", { FamilyControlsError.invalidArgument } as @Sendable () -> FamilyControlsError)
        добавить("FamilyControls.FamilyControlsError.localizedDescription(FamilyControlsError)", "String", "{ $0.localizedDescription } as @Sendable (FamilyControlsError) -> String", { $0.localizedDescription } as @Sendable (FamilyControlsError) -> String)
        добавить("FamilyControls.FamilyControlsError.networkError()", "FamilyControlsError", "{ FamilyControlsError.networkError } as @Sendable () -> FamilyControlsError", { FamilyControlsError.networkError } as @Sendable () -> FamilyControlsError)
        добавить("FamilyControls.FamilyControlsError.rawValue(FamilyControlsError)", "Int", "{ $0.rawValue } as @Sendable (FamilyControlsError) -> Int", { $0.rawValue } as @Sendable (FamilyControlsError) -> Int)
        добавить("FamilyControls.FamilyControlsError.recoverySuggestion(FamilyControlsError)", "String?", "{ $0.recoverySuggestion } as @Sendable (FamilyControlsError) -> String?", { $0.recoverySuggestion } as @Sendable (FamilyControlsError) -> String?)
        добавить("FamilyControls.FamilyControlsError.restricted()", "FamilyControlsError", "{ FamilyControlsError.restricted } as @Sendable () -> FamilyControlsError", { FamilyControlsError.restricted } as @Sendable () -> FamilyControlsError)
        добавить("FamilyControls.FamilyControlsError.unavailable()", "FamilyControlsError", "{ FamilyControlsError.unavailable } as @Sendable () -> FamilyControlsError", { FamilyControlsError.unavailable } as @Sendable () -> FamilyControlsError)
    }
}
#endif
