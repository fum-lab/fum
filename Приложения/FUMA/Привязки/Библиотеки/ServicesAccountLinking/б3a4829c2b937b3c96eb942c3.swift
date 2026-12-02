// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ServicesAccountLinking

extension КаталогAPI {
    mutating func б3a4829c2b937b3c96eb942c3() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ServicesAccountLinking.RegistrationError.!=(RegistrationError,RegistrationError)", "Bool", "{ $0 != $1 } as @Sendable (RegistrationError, RegistrationError) -> Bool", { $0 != $1 } as @Sendable (RegistrationError, RegistrationError) -> Bool)
        добавить("ServicesAccountLinking.RegistrationError.==(RegistrationError,RegistrationError)", "Bool", "{ $0 == $1 } as @Sendable (RegistrationError, RegistrationError) -> Bool", { $0 == $1 } as @Sendable (RegistrationError, RegistrationError) -> Bool)
        добавить("ServicesAccountLinking.RegistrationError.Code.!=(RegistrationError.Code,RegistrationError.Code)", "Bool", "{ $0 != $1 } as @Sendable (RegistrationError.Code, RegistrationError.Code) -> Bool", { $0 != $1 } as @Sendable (RegistrationError.Code, RegistrationError.Code) -> Bool)
        добавить("ServicesAccountLinking.RegistrationError.Code.failed()", "RegistrationError.Code", "{ RegistrationError.Code.failed } as @Sendable () -> RegistrationError.Code", { RegistrationError.Code.failed } as @Sendable () -> RegistrationError.Code)
        добавить("ServicesAccountLinking.RegistrationError.Code.hashValue(RegistrationError.Code)", "Int", "{ $0.hashValue } as @Sendable (RegistrationError.Code) -> Int", { $0.hashValue } as @Sendable (RegistrationError.Code) -> Int)
        добавить("ServicesAccountLinking.RegistrationError.Code.init(rawValue:Int)", "RegistrationError.Code?", "{ RegistrationError.Code(rawValue: $0) } as @Sendable (Int) -> RegistrationError.Code?", { RegistrationError.Code(rawValue: $0) } as @Sendable (Int) -> RegistrationError.Code?)
        добавить("ServicesAccountLinking.RegistrationError.Code.notEligible()", "RegistrationError.Code", "{ RegistrationError.Code.notEligible } as @Sendable () -> RegistrationError.Code", { RegistrationError.Code.notEligible } as @Sendable () -> RegistrationError.Code)
        добавить("ServicesAccountLinking.RegistrationError.Code.rateLimited()", "RegistrationError.Code", "{ RegistrationError.Code.rateLimited } as @Sendable () -> RegistrationError.Code", { RegistrationError.Code.rateLimited } as @Sendable () -> RegistrationError.Code)
        добавить("ServicesAccountLinking.RegistrationError.errorCode(RegistrationError)", "Int", "{ $0.errorCode } as @Sendable (RegistrationError) -> Int", { $0.errorCode } as @Sendable (RegistrationError) -> Int)
        добавить("ServicesAccountLinking.RegistrationError.errorDomain()", "String", "{ RegistrationError.errorDomain } as @Sendable () -> String", { RegistrationError.errorDomain } as @Sendable () -> String)
        добавить("ServicesAccountLinking.RegistrationError.failed()", "RegistrationError.Code", "{ RegistrationError.failed } as @Sendable () -> RegistrationError.Code", { RegistrationError.failed } as @Sendable () -> RegistrationError.Code)
        добавить("ServicesAccountLinking.RegistrationError.hashValue(RegistrationError)", "Int", "{ $0.hashValue } as @Sendable (RegistrationError) -> Int", { $0.hashValue } as @Sendable (RegistrationError) -> Int)
        добавить("ServicesAccountLinking.RegistrationError.localizedDescription(RegistrationError)", "String", "{ $0.localizedDescription } as @Sendable (RegistrationError) -> String", { $0.localizedDescription } as @Sendable (RegistrationError) -> String)
        добавить("ServicesAccountLinking.RegistrationError.notEligible()", "RegistrationError.Code", "{ RegistrationError.notEligible } as @Sendable () -> RegistrationError.Code", { RegistrationError.notEligible } as @Sendable () -> RegistrationError.Code)
        добавить("ServicesAccountLinking.RegistrationError.rateLimited()", "RegistrationError.Code", "{ RegistrationError.rateLimited } as @Sendable () -> RegistrationError.Code", { RegistrationError.rateLimited } as @Sendable () -> RegistrationError.Code)
        добавить("ServicesAccountLinking.RegistrationErrorDomain() get", "String", "{ ServicesAccountLinking.RegistrationErrorDomain } as @Sendable () -> String", { ServicesAccountLinking.RegistrationErrorDomain } as @Sendable () -> String)
        добавить("ServicesAccountLinking.RegistrationErrorRetryAfterKey() get", "String", "{ ServicesAccountLinking.RegistrationErrorRetryAfterKey } as @Sendable () -> String", { ServicesAccountLinking.RegistrationErrorRetryAfterKey } as @Sendable () -> String)
        добавить("ServicesAccountLinking.ResellerAccount.init()", "ResellerAccount", "{ ResellerAccount() } as @MainActor @Sendable () -> ResellerAccount", { ResellerAccount() } as @MainActor @Sendable () -> ResellerAccount, главныйАктор: true)
        добавитьОжидание("ServicesAccountLinking.ResellerAccount.registerIdentifier(String) async throws", "Void", "{ try await ResellerAccount.registerIdentifier($0) } as @Sendable (String) async throws -> Void", { try await ResellerAccount.registerIdentifier($0) } as @Sendable (String) async throws -> Void)
        добавитьОжидание("ServicesAccountLinking.ResellerAccount.registerToken(String) async throws", "Void", "{ try await ResellerAccount.registerToken($0) } as @Sendable (String) async throws -> Void", { try await ResellerAccount.registerToken($0) } as @Sendable (String) async throws -> Void)
    }
}
