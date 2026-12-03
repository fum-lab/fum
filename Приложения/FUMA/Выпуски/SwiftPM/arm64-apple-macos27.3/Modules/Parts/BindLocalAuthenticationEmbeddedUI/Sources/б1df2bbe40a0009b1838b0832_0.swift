// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import LocalAuthentication
import LocalAuthenticationEmbeddedUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1df2bbe40a0009b1838b0832_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("LocalAuthenticationEmbeddedUI.LAAuthenticationView.context(LAAuthenticationView)", "LocalAuthentication.LAContext", "{ $0.context } as @MainActor @Sendable (LAAuthenticationView) -> LocalAuthentication.LAContext", { $0.context } as @MainActor @Sendable (LAAuthenticationView) -> LocalAuthentication.LAContext, зависимости: ["LocalAuthentication"], главныйАктор: true)
        добавить("LocalAuthenticationEmbeddedUI.LAAuthenticationView.init(context:LocalAuthentication.LAContext)", "LAAuthenticationView", "{ LAAuthenticationView(context: $0) } as @MainActor @Sendable (LocalAuthentication.LAContext) -> LAAuthenticationView", { LAAuthenticationView(context: $0) } as @MainActor @Sendable (LocalAuthentication.LAContext) -> LAAuthenticationView, зависимости: ["LocalAuthentication"], главныйАктор: true)
    }
}
#endif
