// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SecurityFoundation
import SecurityInterface

extension КаталогAPI {
    mutating func б04b66bfe8e49f4f59021f736() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SecurityInterface.SFAuthorizationView.authorization(SFAuthorizationView)", "SecurityFoundation.SFAuthorization?", "{ $0.authorization() } as @MainActor @Sendable (SFAuthorizationView) -> SecurityFoundation.SFAuthorization?", { $0.authorization() } as @MainActor @Sendable (SFAuthorizationView) -> SecurityFoundation.SFAuthorization?, зависимости: ["SecurityFoundation"], главныйАктор: true)
    }
}
