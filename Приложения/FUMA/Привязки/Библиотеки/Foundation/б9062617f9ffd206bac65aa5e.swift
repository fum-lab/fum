// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Security

extension КаталогAPI {
    mutating func б9062617f9ffd206bac65aa5e() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Foundation.URLCredential.identity(URLCredential)", "Security.SecIdentity?", "{ $0.identity } as @MainActor @Sendable (URLCredential) -> Security.SecIdentity?", { $0.identity } as @MainActor @Sendable (URLCredential) -> Security.SecIdentity?, зависимости: ["Security"], главныйАктор: true)
        добавить("Foundation.URLCredential.init(trust:Security.SecTrust)", "URLCredential", "{ URLCredential(trust: $0) } as @MainActor @Sendable (Security.SecTrust) -> URLCredential", { URLCredential(trust: $0) } as @MainActor @Sendable (Security.SecTrust) -> URLCredential, зависимости: ["Security"], главныйАктор: true)
        добавить("Foundation.URLError.failureURLPeerTrust(URLError)", "Security.SecTrust?", "{ $0.failureURLPeerTrust } as @MainActor @Sendable (URLError) -> Security.SecTrust?", { $0.failureURLPeerTrust } as @MainActor @Sendable (URLError) -> Security.SecTrust?, зависимости: ["Security"], главныйАктор: true)
        добавить("Foundation.URLProtectionSpace.serverTrust(URLProtectionSpace)", "Security.SecTrust?", "{ $0.serverTrust } as @MainActor @Sendable (URLProtectionSpace) -> Security.SecTrust?", { $0.serverTrust } as @MainActor @Sendable (URLProtectionSpace) -> Security.SecTrust?, зависимости: ["Security"], главныйАктор: true)
    }
}
