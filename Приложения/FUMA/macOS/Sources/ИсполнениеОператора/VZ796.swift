// @generated привязки-VZ.sh | Правьте выпуск SDK или сценарий генерации.
#if compiler(>=6.4) && canImport(AccessoryAccess)
// Создано генератором фум-привязки из карточек API.
import Foundation
import Security
import Virtualization

@available(macOS 27.3, *)

extension КаталогAPI {
    mutating func модуль796() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Virtualization.VZEFISignature.x509Certificate(Security.SecCertificate)", "VZEFISignature", "{ VZEFISignature.x509Certificate($0) } as @Sendable (Security.SecCertificate) -> VZEFISignature", { VZEFISignature.x509Certificate($0) } as @Sendable (Security.SecCertificate) -> VZEFISignature, зависимости: ["Security"])
        добавить("Virtualization.VZEFIVariableStore.enableSecureBoot(VZEFIVariableStore,Security.SecCertificate) throws", "Void", "{ try $0.enableSecureBoot(platformKey: $1) } as @MainActor @Sendable (VZEFIVariableStore, Security.SecCertificate) throws -> Void", { try $0.enableSecureBoot(platformKey: $1) } as @MainActor @Sendable (VZEFIVariableStore, Security.SecCertificate) throws -> Void, зависимости: ["Security"], главныйАктор: true)
    }
}
#endif
