// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Security
import WebKit

extension КаталогAPI {
    mutating func б4def5b2fccd044da681ed134() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WebKit.WKWebView.qualifiedServerTrust(WKWebView)", "Security.SecTrust?", "{ $0.qualifiedServerTrust } as @MainActor @Sendable (WKWebView) -> Security.SecTrust?", { $0.qualifiedServerTrust } as @MainActor @Sendable (WKWebView) -> Security.SecTrust?, зависимости: ["Security"], главныйАктор: true)
        добавить("WebKit.WKWebView.serverTrust(WKWebView)", "Security.SecTrust?", "{ $0.serverTrust } as @MainActor @Sendable (WKWebView) -> Security.SecTrust?", { $0.serverTrust } as @MainActor @Sendable (WKWebView) -> Security.SecTrust?, зависимости: ["Security"], главныйАктор: true)
        добавить("WebKit.WebPage.qualifiedServerTrust(WebPage)", "Security.SecTrust?", "{ $0.qualifiedServerTrust } as @MainActor @Sendable (WebPage) -> Security.SecTrust?", { $0.qualifiedServerTrust } as @MainActor @Sendable (WebPage) -> Security.SecTrust?, зависимости: ["Security"], главныйАктор: true)
        добавить("WebKit.WebPage.serverTrust(WebPage)", "Security.SecTrust?", "{ $0.serverTrust } as @MainActor @Sendable (WebPage) -> Security.SecTrust?", { $0.serverTrust } as @MainActor @Sendable (WebPage) -> Security.SecTrust?, зависимости: ["Security"], главныйАктор: true)
    }
}
