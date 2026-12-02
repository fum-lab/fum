// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SecurityFoundation
import SecurityInterface

extension КаталогAPI {
    mutating func модуль691() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SecurityInterface.SFAuthorizationView.authorization(SFAuthorizationView)", "SecurityFoundation.SFAuthorization?", "{ $0.authorization() } as @MainActor @Sendable (SFAuthorizationView) -> SecurityFoundation.SFAuthorization?", { $0.authorization() } as @MainActor @Sendable (SFAuthorizationView) -> SecurityFoundation.SFAuthorization?, зависимости: ["SecurityFoundation"], главныйАктор: true)
    }
}
