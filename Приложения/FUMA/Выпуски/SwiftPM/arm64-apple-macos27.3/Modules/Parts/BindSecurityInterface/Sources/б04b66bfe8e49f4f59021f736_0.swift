// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SecurityFoundation
import SecurityInterface

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б04b66bfe8e49f4f59021f736_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SecurityInterface.SFAuthorizationView.authorization(SFAuthorizationView)", "SecurityFoundation.SFAuthorization?", "{ $0.authorization() } as @MainActor @Sendable (SFAuthorizationView) -> SecurityFoundation.SFAuthorization?", { $0.authorization() } as @MainActor @Sendable (SFAuthorizationView) -> SecurityFoundation.SFAuthorization?, зависимости: ["SecurityFoundation"], главныйАктор: true)
    }
}
#endif
