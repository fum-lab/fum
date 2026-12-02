// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreWLAN
import Foundation
import SecurityFoundation

extension КаталогAPI {
    mutating func бe7e702c83753a6595479b5e0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreWLAN.CWInterface.commitConfiguration(CWInterface,CWConfiguration,SecurityFoundation.SFAuthorization?) throws", "Void", "{ try $0.commitConfiguration($1, authorization: $2) } as @MainActor @Sendable (CWInterface, CWConfiguration, SecurityFoundation.SFAuthorization?) throws -> Void", { try $0.commitConfiguration($1, authorization: $2) } as @MainActor @Sendable (CWInterface, CWConfiguration, SecurityFoundation.SFAuthorization?) throws -> Void, зависимости: ["SecurityFoundation"], главныйАктор: true)
    }
}
