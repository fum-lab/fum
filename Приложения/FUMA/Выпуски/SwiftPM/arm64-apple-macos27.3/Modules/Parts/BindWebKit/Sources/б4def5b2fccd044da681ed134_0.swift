// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Security
import WebKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4def5b2fccd044da681ed134_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WebKit.WKWebView.qualifiedServerTrust(WKWebView)", "Security.SecTrust?", "{ $0.qualifiedServerTrust } as @MainActor @Sendable (WKWebView) -> Security.SecTrust?", { $0.qualifiedServerTrust } as @MainActor @Sendable (WKWebView) -> Security.SecTrust?, зависимости: ["Security"], главныйАктор: true)
        добавить("WebKit.WKWebView.serverTrust(WKWebView)", "Security.SecTrust?", "{ $0.serverTrust } as @MainActor @Sendable (WKWebView) -> Security.SecTrust?", { $0.serverTrust } as @MainActor @Sendable (WKWebView) -> Security.SecTrust?, зависимости: ["Security"], главныйАктор: true)
        добавить("WebKit.WebPage.qualifiedServerTrust(WebPage)", "Security.SecTrust?", "{ $0.qualifiedServerTrust } as @MainActor @Sendable (WebPage) -> Security.SecTrust?", { $0.qualifiedServerTrust } as @MainActor @Sendable (WebPage) -> Security.SecTrust?, зависимости: ["Security"], главныйАктор: true)
        добавить("WebKit.WebPage.serverTrust(WebPage)", "Security.SecTrust?", "{ $0.serverTrust } as @MainActor @Sendable (WebPage) -> Security.SecTrust?", { $0.serverTrust } as @MainActor @Sendable (WebPage) -> Security.SecTrust?, зависимости: ["Security"], главныйАктор: true)
    }
}
#endif
