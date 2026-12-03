// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CryptoKit
import Foundation
import LocalAuthentication

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe71e3293fd40425a8685a19a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CryptoKit.SecureEnclave.P256.KeyAgreement.PrivateKey.init(dataRepresentation:Foundation.Data,authenticationContext:LocalAuthentication.LAContext?) throws", "SecureEnclave.P256.KeyAgreement.PrivateKey", "{ try SecureEnclave.P256.KeyAgreement.PrivateKey(dataRepresentation: $0, authenticationContext: $1) } as @MainActor @Sendable (Foundation.Data, LocalAuthentication.LAContext?) throws -> SecureEnclave.P256.KeyAgreement.PrivateKey", { try SecureEnclave.P256.KeyAgreement.PrivateKey(dataRepresentation: $0, authenticationContext: $1) } as @MainActor @Sendable (Foundation.Data, LocalAuthentication.LAContext?) throws -> SecureEnclave.P256.KeyAgreement.PrivateKey, зависимости: ["LocalAuthentication"], главныйАктор: true)
        добавить("CryptoKit.SecureEnclave.P256.Signing.PrivateKey.init(dataRepresentation:Foundation.Data,authenticationContext:LocalAuthentication.LAContext?) throws", "SecureEnclave.P256.Signing.PrivateKey", "{ try SecureEnclave.P256.Signing.PrivateKey(dataRepresentation: $0, authenticationContext: $1) } as @MainActor @Sendable (Foundation.Data, LocalAuthentication.LAContext?) throws -> SecureEnclave.P256.Signing.PrivateKey", { try SecureEnclave.P256.Signing.PrivateKey(dataRepresentation: $0, authenticationContext: $1) } as @MainActor @Sendable (Foundation.Data, LocalAuthentication.LAContext?) throws -> SecureEnclave.P256.Signing.PrivateKey, зависимости: ["LocalAuthentication"], главныйАктор: true)
    }
}
#endif
