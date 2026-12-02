// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CryptoKit
import Foundation

extension КаталогAPI {
    mutating func бa4eb832be2f938efc1acf85a() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CryptoKit.SecureEnclave.P256.KeyAgreement.PrivateKey.init(dataRepresentation:Foundation.Data) throws", "SecureEnclave.P256.KeyAgreement.PrivateKey", "{ try SecureEnclave.P256.KeyAgreement.PrivateKey(dataRepresentation: $0) } as @Sendable (Foundation.Data) throws -> SecureEnclave.P256.KeyAgreement.PrivateKey", { try SecureEnclave.P256.KeyAgreement.PrivateKey(dataRepresentation: $0) } as @Sendable (Foundation.Data) throws -> SecureEnclave.P256.KeyAgreement.PrivateKey)
        добавить("CryptoKit.SecureEnclave.P256.Signing.PrivateKey.init(dataRepresentation:Foundation.Data) throws", "SecureEnclave.P256.Signing.PrivateKey", "{ try SecureEnclave.P256.Signing.PrivateKey(dataRepresentation: $0) } as @Sendable (Foundation.Data) throws -> SecureEnclave.P256.Signing.PrivateKey", { try SecureEnclave.P256.Signing.PrivateKey(dataRepresentation: $0) } as @Sendable (Foundation.Data) throws -> SecureEnclave.P256.Signing.PrivateKey)
    }
}
