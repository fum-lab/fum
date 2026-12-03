// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreWLAN
import Foundation
import Security

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa7776213d9fbcb7a0430ce37_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreWLAN.CWInterface.associate(CWInterface,CWNetwork,Security.SecIdentity?,String?,String?) throws", "Void", "{ try $0.associate(toEnterpriseNetwork: $1, identity: $2, username: $3, password: $4) } as @MainActor @Sendable (CWInterface, CWNetwork, Security.SecIdentity?, String?, String?) throws -> Void", { try $0.associate(toEnterpriseNetwork: $1, identity: $2, username: $3, password: $4) } as @MainActor @Sendable (CWInterface, CWNetwork, Security.SecIdentity?, String?, String?) throws -> Void, зависимости: ["Security"], главныйАктор: true)
    }
}
#endif
