// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AuthenticationServices
import CryptoKit
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc7c3b2e7fdd020c6e1b20763_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AuthenticationServices.ASAuthorizationPublicKeyCredentialPRFAssertionOutput.first(ASAuthorizationPublicKeyCredentialPRFAssertionOutput)", "CryptoKit.SymmetricKey", "{ $0.first } as @MainActor @Sendable (ASAuthorizationPublicKeyCredentialPRFAssertionOutput) -> CryptoKit.SymmetricKey", { $0.first } as @MainActor @Sendable (ASAuthorizationPublicKeyCredentialPRFAssertionOutput) -> CryptoKit.SymmetricKey, зависимости: ["CryptoKit"], главныйАктор: true)
        добавить("AuthenticationServices.ASAuthorizationPublicKeyCredentialPRFAssertionOutput.init(first:CryptoKit.SymmetricKey,second:CryptoKit.SymmetricKey?)", "ASAuthorizationPublicKeyCredentialPRFAssertionOutput", "{ ASAuthorizationPublicKeyCredentialPRFAssertionOutput(first: $0, second: $1) } as @MainActor @Sendable (CryptoKit.SymmetricKey, CryptoKit.SymmetricKey?) -> ASAuthorizationPublicKeyCredentialPRFAssertionOutput", { ASAuthorizationPublicKeyCredentialPRFAssertionOutput(first: $0, second: $1) } as @MainActor @Sendable (CryptoKit.SymmetricKey, CryptoKit.SymmetricKey?) -> ASAuthorizationPublicKeyCredentialPRFAssertionOutput, зависимости: ["CryptoKit"], главныйАктор: true)
        добавить("AuthenticationServices.ASAuthorizationPublicKeyCredentialPRFAssertionOutput.second(ASAuthorizationPublicKeyCredentialPRFAssertionOutput)", "CryptoKit.SymmetricKey?", "{ $0.second } as @MainActor @Sendable (ASAuthorizationPublicKeyCredentialPRFAssertionOutput) -> CryptoKit.SymmetricKey?", { $0.second } as @MainActor @Sendable (ASAuthorizationPublicKeyCredentialPRFAssertionOutput) -> CryptoKit.SymmetricKey?, зависимости: ["CryptoKit"], главныйАктор: true)
        добавить("AuthenticationServices.ASAuthorizationPublicKeyCredentialPRFRegistrationOutput.first(ASAuthorizationPublicKeyCredentialPRFRegistrationOutput)", "CryptoKit.SymmetricKey?", "{ $0.first } as @MainActor @Sendable (ASAuthorizationPublicKeyCredentialPRFRegistrationOutput) -> CryptoKit.SymmetricKey?", { $0.first } as @MainActor @Sendable (ASAuthorizationPublicKeyCredentialPRFRegistrationOutput) -> CryptoKit.SymmetricKey?, зависимости: ["CryptoKit"], главныйАктор: true)
        добавить("AuthenticationServices.ASAuthorizationPublicKeyCredentialPRFRegistrationOutput.init(first:CryptoKit.SymmetricKey,second:CryptoKit.SymmetricKey?)", "ASAuthorizationPublicKeyCredentialPRFRegistrationOutput", "{ ASAuthorizationPublicKeyCredentialPRFRegistrationOutput(first: $0, second: $1) } as @MainActor @Sendable (CryptoKit.SymmetricKey, CryptoKit.SymmetricKey?) -> ASAuthorizationPublicKeyCredentialPRFRegistrationOutput", { ASAuthorizationPublicKeyCredentialPRFRegistrationOutput(first: $0, second: $1) } as @MainActor @Sendable (CryptoKit.SymmetricKey, CryptoKit.SymmetricKey?) -> ASAuthorizationPublicKeyCredentialPRFRegistrationOutput, зависимости: ["CryptoKit"], главныйАктор: true)
        добавить("AuthenticationServices.ASAuthorizationPublicKeyCredentialPRFRegistrationOutput.second(ASAuthorizationPublicKeyCredentialPRFRegistrationOutput)", "CryptoKit.SymmetricKey?", "{ $0.second } as @MainActor @Sendable (ASAuthorizationPublicKeyCredentialPRFRegistrationOutput) -> CryptoKit.SymmetricKey?", { $0.second } as @MainActor @Sendable (ASAuthorizationPublicKeyCredentialPRFRegistrationOutput) -> CryptoKit.SymmetricKey?, зависимости: ["CryptoKit"], главныйАктор: true)
    }
}
#endif
