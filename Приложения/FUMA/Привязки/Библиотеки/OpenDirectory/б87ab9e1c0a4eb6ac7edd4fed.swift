// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import OpenDirectory
import SecurityFoundation

extension КаталогAPI {
    mutating func б87ab9e1c0a4eb6ac7edd4fed() {
        часть0()
    }

    private mutating func часть0() {
        добавить("OpenDirectory.ODSession.configurationAuthorizationAllowingUserInteraction(ODSession,Bool) throws", "SecurityFoundation.SFAuthorization", "{ try $0.configurationAuthorizationAllowingUserInteraction($1) } as @MainActor @Sendable (ODSession, Bool) throws -> SecurityFoundation.SFAuthorization", { try $0.configurationAuthorizationAllowingUserInteraction($1) } as @MainActor @Sendable (ODSession, Bool) throws -> SecurityFoundation.SFAuthorization, зависимости: ["SecurityFoundation"], главныйАктор: true)
    }
}
