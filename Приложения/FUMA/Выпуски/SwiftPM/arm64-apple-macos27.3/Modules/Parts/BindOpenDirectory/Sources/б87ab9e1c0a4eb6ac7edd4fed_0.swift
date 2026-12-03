// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import OpenDirectory
import SecurityFoundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б87ab9e1c0a4eb6ac7edd4fed_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("OpenDirectory.ODSession.configurationAuthorizationAllowingUserInteraction(ODSession,Bool) throws", "SecurityFoundation.SFAuthorization", "{ try $0.configurationAuthorizationAllowingUserInteraction($1) } as @MainActor @Sendable (ODSession, Bool) throws -> SecurityFoundation.SFAuthorization", { try $0.configurationAuthorizationAllowingUserInteraction($1) } as @MainActor @Sendable (ODSession, Bool) throws -> SecurityFoundation.SFAuthorization, зависимости: ["SecurityFoundation"], главныйАктор: true)
    }
}
#endif
