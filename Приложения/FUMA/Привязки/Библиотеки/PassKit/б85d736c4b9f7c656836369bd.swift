// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import PassKit

extension КаталогAPI {
    mutating func б85d736c4b9f7c656836369bd() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PassKit.JPKIPassContents.Error.appNotForeground()", "JPKIPassContents.Error", "{ JPKIPassContents.Error.appNotForeground } as @Sendable () -> JPKIPassContents.Error", { JPKIPassContents.Error.appNotForeground } as @Sendable () -> JPKIPassContents.Error)
        добавить("PassKit.JPKIPassContents.Error.invalidInput()", "JPKIPassContents.Error", "{ JPKIPassContents.Error.invalidInput } as @Sendable () -> JPKIPassContents.Error", { JPKIPassContents.Error.invalidInput } as @Sendable () -> JPKIPassContents.Error)
        добавить("PassKit.JPKIPassContents.Error.localizedDescription(JPKIPassContents.Error)", "String", "{ $0.localizedDescription } as @Sendable (JPKIPassContents.Error) -> String", { $0.localizedDescription } as @Sendable (JPKIPassContents.Error) -> String)
        добавить("PassKit.JPKIPassContents.Error.resourceNotAvailable()", "JPKIPassContents.Error", "{ JPKIPassContents.Error.resourceNotAvailable } as @Sendable () -> JPKIPassContents.Error", { JPKIPassContents.Error.resourceNotAvailable } as @Sendable () -> JPKIPassContents.Error)
        добавить("PassKit.JPKIPassContents.Error.unknownError()", "JPKIPassContents.Error", "{ JPKIPassContents.Error.unknownError } as @Sendable () -> JPKIPassContents.Error", { JPKIPassContents.Error.unknownError } as @Sendable () -> JPKIPassContents.Error)
        добавить("PassKit.JPKIPassContents.Error.userAuthenticationFailed(remainingRetryAttempts:Int)", "JPKIPassContents.Error", "{ JPKIPassContents.Error.userAuthenticationFailed(remainingRetryAttempts: $0) } as @Sendable (Int) -> JPKIPassContents.Error", { JPKIPassContents.Error.userAuthenticationFailed(remainingRetryAttempts: $0) } as @Sendable (Int) -> JPKIPassContents.Error)
        добавить("PassKit.JPKIPassContents.SigningIdentity.AuthenticationType.password(String)", "JPKIPassContents.SigningIdentity.AuthenticationType", "{ JPKIPassContents.SigningIdentity.AuthenticationType.password($0) } as @MainActor @Sendable (String) -> JPKIPassContents.SigningIdentity.AuthenticationType", { JPKIPassContents.SigningIdentity.AuthenticationType.password($0) } as @MainActor @Sendable (String) -> JPKIPassContents.SigningIdentity.AuthenticationType, главныйАктор: true)
        добавить("PassKit.JPKIPassContents.UserIdentity.AuthenticationType.pin(String)", "JPKIPassContents.UserIdentity.AuthenticationType", "{ JPKIPassContents.UserIdentity.AuthenticationType.pin($0) } as @MainActor @Sendable (String) -> JPKIPassContents.UserIdentity.AuthenticationType", { JPKIPassContents.UserIdentity.AuthenticationType.pin($0) } as @MainActor @Sendable (String) -> JPKIPassContents.UserIdentity.AuthenticationType, главныйАктор: true)
        добавить("PassKit.JPKIPassContents.UserIdentity.AuthenticationType.systemBiometric()", "JPKIPassContents.UserIdentity.AuthenticationType", "{ JPKIPassContents.UserIdentity.AuthenticationType.systemBiometric } as @MainActor @Sendable () -> JPKIPassContents.UserIdentity.AuthenticationType", { JPKIPassContents.UserIdentity.AuthenticationType.systemBiometric } as @MainActor @Sendable () -> JPKIPassContents.UserIdentity.AuthenticationType, главныйАктор: true)
        добавить("PassKit.JPKIPassContents.signingIdentity(JPKIPassContents)", "JPKIPassContents.SigningIdentity?", "{ $0.signingIdentity } as @MainActor @Sendable (JPKIPassContents) -> JPKIPassContents.SigningIdentity?", { $0.signingIdentity } as @MainActor @Sendable (JPKIPassContents) -> JPKIPassContents.SigningIdentity?, главныйАктор: true)
        добавить("PassKit.JPKIPassContents.userIdentity(JPKIPassContents)", "JPKIPassContents.UserIdentity?", "{ $0.userIdentity } as @MainActor @Sendable (JPKIPassContents) -> JPKIPassContents.UserIdentity?", { $0.userIdentity } as @MainActor @Sendable (JPKIPassContents) -> JPKIPassContents.UserIdentity?, главныйАктор: true)
    }
}
