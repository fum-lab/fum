// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Collaboration
import Foundation
import Security

extension КаталогAPI {
    mutating func бb73d032eacb4b89f5985f0c0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Collaboration.CBUserIdentity.certificate(CBUserIdentity)", "Security.SecCertificate?", "{ $0.certificate } as @MainActor @Sendable (CBUserIdentity) -> Security.SecCertificate?", { $0.certificate } as @MainActor @Sendable (CBUserIdentity) -> Security.SecCertificate?, зависимости: ["Security"], главныйАктор: true)
    }
}
