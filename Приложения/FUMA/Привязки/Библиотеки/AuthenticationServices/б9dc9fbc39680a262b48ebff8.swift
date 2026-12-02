// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AuthenticationServices
import Foundation
import SwiftUI

extension КаталогAPI {
    mutating func б9dc9fbc39680a262b48ebff8() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("AuthenticationServices.WebAuthenticationSession.authenticate(WebAuthenticationSession,Foundation.URL,String,WebAuthenticationSession.BrowserSession?) async throws", "Foundation.URL", "{ try await $0.authenticate(using: $1, callbackURLScheme: $2, preferredBrowserSession: $3) } as @Sendable (WebAuthenticationSession, Foundation.URL, String, WebAuthenticationSession.BrowserSession?) async throws -> Foundation.URL", { try await $0.authenticate(using: $1, callbackURLScheme: $2, preferredBrowserSession: $3) } as @Sendable (WebAuthenticationSession, Foundation.URL, String, WebAuthenticationSession.BrowserSession?) async throws -> Foundation.URL, зависимости: ["SwiftUI"])
    }
}
