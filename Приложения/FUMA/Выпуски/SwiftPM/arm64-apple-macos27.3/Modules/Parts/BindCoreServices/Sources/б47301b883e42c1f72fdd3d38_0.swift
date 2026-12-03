// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreServices
import Foundation
import Security

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б47301b883e42c1f72fdd3d38_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreServices.CSIdentitySetCertificate(CSIdentity,Security.SecCertificate)", "Void", "CoreServices.CSIdentitySetCertificate as @MainActor @Sendable (CSIdentity, Security.SecCertificate) -> Void", CoreServices.CSIdentitySetCertificate as @MainActor @Sendable (CSIdentity, Security.SecCertificate) -> Void, зависимости: ["Security"], главныйАктор: true)
    }
}
#endif
