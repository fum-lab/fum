// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AuthenticationServices
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4390274e1997bf7c43eb315d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AuthenticationServices.SignInWithAppleButton.Label.continue()", "SignInWithAppleButton.Label", "{ SignInWithAppleButton.Label.continue } as @MainActor @Sendable () -> SignInWithAppleButton.Label", { SignInWithAppleButton.Label.continue } as @MainActor @Sendable () -> SignInWithAppleButton.Label, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("AuthenticationServices.SignInWithAppleButton.Label.signIn()", "SignInWithAppleButton.Label", "{ SignInWithAppleButton.Label.signIn } as @MainActor @Sendable () -> SignInWithAppleButton.Label", { SignInWithAppleButton.Label.signIn } as @MainActor @Sendable () -> SignInWithAppleButton.Label, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("AuthenticationServices.SignInWithAppleButton.Label.signUp()", "SignInWithAppleButton.Label", "{ SignInWithAppleButton.Label.signUp } as @MainActor @Sendable () -> SignInWithAppleButton.Label", { SignInWithAppleButton.Label.signUp } as @MainActor @Sendable () -> SignInWithAppleButton.Label, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("AuthenticationServices.SignInWithAppleButton.Style.black()", "SignInWithAppleButton.Style", "{ SignInWithAppleButton.Style.black } as @MainActor @Sendable () -> SignInWithAppleButton.Style", { SignInWithAppleButton.Style.black } as @MainActor @Sendable () -> SignInWithAppleButton.Style, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("AuthenticationServices.SignInWithAppleButton.Style.white()", "SignInWithAppleButton.Style", "{ SignInWithAppleButton.Style.white } as @MainActor @Sendable () -> SignInWithAppleButton.Style", { SignInWithAppleButton.Style.white } as @MainActor @Sendable () -> SignInWithAppleButton.Style, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("AuthenticationServices.SignInWithAppleButton.Style.whiteOutline()", "SignInWithAppleButton.Style", "{ SignInWithAppleButton.Style.whiteOutline } as @MainActor @Sendable () -> SignInWithAppleButton.Style", { SignInWithAppleButton.Style.whiteOutline } as @MainActor @Sendable () -> SignInWithAppleButton.Style, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("AuthenticationServices.WebAuthenticationSession.BrowserSession.ephemeral()", "WebAuthenticationSession.BrowserSession", "{ WebAuthenticationSession.BrowserSession.ephemeral } as @Sendable () -> WebAuthenticationSession.BrowserSession", { WebAuthenticationSession.BrowserSession.ephemeral } as @Sendable () -> WebAuthenticationSession.BrowserSession, зависимости: ["SwiftUI"])
        добавить("AuthenticationServices.WebAuthenticationSession.BrowserSession.shared()", "WebAuthenticationSession.BrowserSession", "{ WebAuthenticationSession.BrowserSession.shared } as @Sendable () -> WebAuthenticationSession.BrowserSession", { WebAuthenticationSession.BrowserSession.shared } as @Sendable () -> WebAuthenticationSession.BrowserSession, зависимости: ["SwiftUI"])
    }
}
#endif
