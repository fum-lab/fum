// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Security
import Virtualization

extension КаталогAPI {
    mutating func б4dc867bb491f8ef2ef0cfa61() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Virtualization.VZEFISignature.x509Certificate(Security.SecCertificate)", "VZEFISignature", "{ VZEFISignature.x509Certificate($0) } as @Sendable (Security.SecCertificate) -> VZEFISignature", { VZEFISignature.x509Certificate($0) } as @Sendable (Security.SecCertificate) -> VZEFISignature, зависимости: ["Security"])
        добавить("Virtualization.VZEFIVariableStore.enableSecureBoot(VZEFIVariableStore,Security.SecCertificate) throws", "Void", "{ try $0.enableSecureBoot(platformKey: $1) } as @MainActor @Sendable (VZEFIVariableStore, Security.SecCertificate) throws -> Void", { try $0.enableSecureBoot(platformKey: $1) } as @MainActor @Sendable (VZEFIVariableStore, Security.SecCertificate) throws -> Void, зависимости: ["Security"], главныйАктор: true)
    }
}
