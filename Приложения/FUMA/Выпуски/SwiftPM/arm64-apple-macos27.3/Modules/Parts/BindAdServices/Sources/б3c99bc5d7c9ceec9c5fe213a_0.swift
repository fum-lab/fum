// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AdServices
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б3c99bc5d7c9ceec9c5fe213a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AdServices.AAAttribution.attributionToken() throws", "String", "{ try AAAttribution.attributionToken() } as @Sendable () throws -> String", { try AAAttribution.attributionToken() } as @Sendable () throws -> String)
        добавить("AdServices.AAAttributionError.!=(AAAttributionError,AAAttributionError)", "Bool", "{ $0 != $1 } as @Sendable (AAAttributionError, AAAttributionError) -> Bool", { $0 != $1 } as @Sendable (AAAttributionError, AAAttributionError) -> Bool)
        добавить("AdServices.AAAttributionError.==(AAAttributionError,AAAttributionError)", "Bool", "{ $0 == $1 } as @Sendable (AAAttributionError, AAAttributionError) -> Bool", { $0 == $1 } as @Sendable (AAAttributionError, AAAttributionError) -> Bool)
        добавить("AdServices.AAAttributionError.Code.!=(AAAttributionError.Code,AAAttributionError.Code)", "Bool", "{ $0 != $1 } as @Sendable (AAAttributionError.Code, AAAttributionError.Code) -> Bool", { $0 != $1 } as @Sendable (AAAttributionError.Code, AAAttributionError.Code) -> Bool)
        добавить("AdServices.AAAttributionError.Code.hashValue(AAAttributionError.Code)", "Int", "{ $0.hashValue } as @Sendable (AAAttributionError.Code) -> Int", { $0.hashValue } as @Sendable (AAAttributionError.Code) -> Int)
        добавить("AdServices.AAAttributionError.Code.init(rawValue:Int)", "AAAttributionError.Code?", "{ AAAttributionError.Code(rawValue: $0) } as @Sendable (Int) -> AAAttributionError.Code?", { AAAttributionError.Code(rawValue: $0) } as @Sendable (Int) -> AAAttributionError.Code?)
        добавить("AdServices.AAAttributionError.Code.internalError()", "AAAttributionError.Code", "{ AAAttributionError.Code.internalError } as @Sendable () -> AAAttributionError.Code", { AAAttributionError.Code.internalError } as @Sendable () -> AAAttributionError.Code)
        добавить("AdServices.AAAttributionError.Code.networkError()", "AAAttributionError.Code", "{ AAAttributionError.Code.networkError } as @Sendable () -> AAAttributionError.Code", { AAAttributionError.Code.networkError } as @Sendable () -> AAAttributionError.Code)
        добавить("AdServices.AAAttributionError.Code.platformNotSupported()", "AAAttributionError.Code", "{ AAAttributionError.Code.platformNotSupported } as @Sendable () -> AAAttributionError.Code", { AAAttributionError.Code.platformNotSupported } as @Sendable () -> AAAttributionError.Code)
        добавить("AdServices.AAAttributionError.errorCode(AAAttributionError)", "Int", "{ $0.errorCode } as @Sendable (AAAttributionError) -> Int", { $0.errorCode } as @Sendable (AAAttributionError) -> Int)
        добавить("AdServices.AAAttributionError.errorDomain()", "String", "{ AAAttributionError.errorDomain } as @Sendable () -> String", { AAAttributionError.errorDomain } as @Sendable () -> String)
        добавить("AdServices.AAAttributionError.hashValue(AAAttributionError)", "Int", "{ $0.hashValue } as @Sendable (AAAttributionError) -> Int", { $0.hashValue } as @Sendable (AAAttributionError) -> Int)
        добавить("AdServices.AAAttributionError.internalError()", "AAAttributionError.Code", "{ AAAttributionError.internalError } as @Sendable () -> AAAttributionError.Code", { AAAttributionError.internalError } as @Sendable () -> AAAttributionError.Code)
        добавить("AdServices.AAAttributionError.localizedDescription(AAAttributionError)", "String", "{ $0.localizedDescription } as @Sendable (AAAttributionError) -> String", { $0.localizedDescription } as @Sendable (AAAttributionError) -> String)
        добавить("AdServices.AAAttributionError.networkError()", "AAAttributionError.Code", "{ AAAttributionError.networkError } as @Sendable () -> AAAttributionError.Code", { AAAttributionError.networkError } as @Sendable () -> AAAttributionError.Code)
        добавить("AdServices.AAAttributionError.platformNotSupported()", "AAAttributionError.Code", "{ AAAttributionError.platformNotSupported } as @Sendable () -> AAAttributionError.Code", { AAAttributionError.platformNotSupported } as @Sendable () -> AAAttributionError.Code)
        добавить("AdServices.AAAttributionErrorDomain() get", "String", "{ AdServices.AAAttributionErrorDomain } as @Sendable () -> String", { AdServices.AAAttributionErrorDomain } as @Sendable () -> String)
    }
}
#endif
