// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CryptoKit
import Foundation
import LocalAuthentication

extension КаталогAPI {
    mutating func бe71e3293fd40425a8685a19a() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CryptoKit.SecureEnclave.P256.KeyAgreement.PrivateKey.init(dataRepresentation:Foundation.Data,authenticationContext:LocalAuthentication.LAContext?) throws", "SecureEnclave.P256.KeyAgreement.PrivateKey", "{ try SecureEnclave.P256.KeyAgreement.PrivateKey(dataRepresentation: $0, authenticationContext: $1) } as @MainActor @Sendable (Foundation.Data, LocalAuthentication.LAContext?) throws -> SecureEnclave.P256.KeyAgreement.PrivateKey", { try SecureEnclave.P256.KeyAgreement.PrivateKey(dataRepresentation: $0, authenticationContext: $1) } as @MainActor @Sendable (Foundation.Data, LocalAuthentication.LAContext?) throws -> SecureEnclave.P256.KeyAgreement.PrivateKey, зависимости: ["LocalAuthentication"], главныйАктор: true)
        добавить("CryptoKit.SecureEnclave.P256.Signing.PrivateKey.init(dataRepresentation:Foundation.Data,authenticationContext:LocalAuthentication.LAContext?) throws", "SecureEnclave.P256.Signing.PrivateKey", "{ try SecureEnclave.P256.Signing.PrivateKey(dataRepresentation: $0, authenticationContext: $1) } as @MainActor @Sendable (Foundation.Data, LocalAuthentication.LAContext?) throws -> SecureEnclave.P256.Signing.PrivateKey", { try SecureEnclave.P256.Signing.PrivateKey(dataRepresentation: $0, authenticationContext: $1) } as @MainActor @Sendable (Foundation.Data, LocalAuthentication.LAContext?) throws -> SecureEnclave.P256.Signing.PrivateKey, зависимости: ["LocalAuthentication"], главныйАктор: true)
    }
}
