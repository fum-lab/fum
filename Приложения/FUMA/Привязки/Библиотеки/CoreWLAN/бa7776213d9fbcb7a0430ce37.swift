// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreWLAN
import Foundation
import Security

extension КаталогAPI {
    mutating func бa7776213d9fbcb7a0430ce37() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreWLAN.CWInterface.associate(CWInterface,CWNetwork,Security.SecIdentity?,String?,String?) throws", "Void", "{ try $0.associate(toEnterpriseNetwork: $1, identity: $2, username: $3, password: $4) } as @MainActor @Sendable (CWInterface, CWNetwork, Security.SecIdentity?, String?, String?) throws -> Void", { try $0.associate(toEnterpriseNetwork: $1, identity: $2, username: $3, password: $4) } as @MainActor @Sendable (CWInterface, CWNetwork, Security.SecIdentity?, String?, String?) throws -> Void, зависимости: ["Security"], главныйАктор: true)
    }
}
