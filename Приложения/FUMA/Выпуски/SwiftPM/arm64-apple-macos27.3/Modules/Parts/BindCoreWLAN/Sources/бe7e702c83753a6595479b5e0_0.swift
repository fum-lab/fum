// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreWLAN
import Foundation
import SecurityFoundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe7e702c83753a6595479b5e0_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreWLAN.CWInterface.commitConfiguration(CWInterface,CWConfiguration,SecurityFoundation.SFAuthorization?) throws", "Void", "{ try $0.commitConfiguration($1, authorization: $2) } as @MainActor @Sendable (CWInterface, CWConfiguration, SecurityFoundation.SFAuthorization?) throws -> Void", { try $0.commitConfiguration($1, authorization: $2) } as @MainActor @Sendable (CWInterface, CWConfiguration, SecurityFoundation.SFAuthorization?) throws -> Void, зависимости: ["SecurityFoundation"], главныйАктор: true)
    }
}
#endif
