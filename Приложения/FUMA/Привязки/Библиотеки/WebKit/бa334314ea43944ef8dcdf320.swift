// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import WebKit

extension КаталогAPI {
    mutating func бa334314ea43944ef8dcdf320() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WebKit.WKImmersiveEnvironment.sourceFrame(WKImmersiveEnvironment)", "WKFrameInfo", "{ $0.sourceFrame } as @MainActor @Sendable (WKImmersiveEnvironment) -> WKFrameInfo", { $0.sourceFrame } as @MainActor @Sendable (WKImmersiveEnvironment) -> WKFrameInfo, главныйАктор: true)
        добавить("WebKit.WKPreferences.isLookToScrollEnabled(WKPreferences)", "Bool", "{ $0.isLookToScrollEnabled } as @MainActor @Sendable (WKPreferences) -> Bool", { $0.isLookToScrollEnabled } as @MainActor @Sendable (WKPreferences) -> Bool, главныйАктор: true)
        добавитьИзменение("WebKit.WKPreferences.isLookToScrollEnabled(WKPreferences,Bool) set", "Void", "{ $0.isLookToScrollEnabled = $1 } as @MainActor @Sendable (inout WKPreferences, Bool) -> Void", { $0.isLookToScrollEnabled = $1 } as @MainActor @Sendable (inout WKPreferences, Bool) -> Void, главныйАктор: true)
        добавитьОжидание("WebKit.WKWebView.dismissImmersiveEnvironment(WKWebView) async", "Void", "{ await $0.dismissImmersiveEnvironment() } as @Sendable (WKWebView) async -> Void", { await $0.dismissImmersiveEnvironment() } as @Sendable (WKWebView) async -> Void)
        добавить("WebKit.WKWebViewConfiguration.allowsImmersiveEnvironments(WKWebViewConfiguration)", "Bool", "{ $0.allowsImmersiveEnvironments } as @MainActor @Sendable (WKWebViewConfiguration) -> Bool", { $0.allowsImmersiveEnvironments } as @MainActor @Sendable (WKWebViewConfiguration) -> Bool, главныйАктор: true)
        добавитьИзменение("WebKit.WKWebViewConfiguration.allowsImmersiveEnvironments(WKWebViewConfiguration,Bool) set", "Void", "{ $0.allowsImmersiveEnvironments = $1 } as @MainActor @Sendable (inout WKWebViewConfiguration, Bool) -> Void", { $0.allowsImmersiveEnvironments = $1 } as @MainActor @Sendable (inout WKWebViewConfiguration, Bool) -> Void, главныйАктор: true)
        добавить("WebKit.WebPage.Configuration.allowsImmersiveEnvironments(WebPage.Configuration)", "Bool", "{ $0.allowsImmersiveEnvironments } as @MainActor @Sendable (WebPage.Configuration) -> Bool", { $0.allowsImmersiveEnvironments } as @MainActor @Sendable (WebPage.Configuration) -> Bool, главныйАктор: true)
        добавитьИзменение("WebKit.WebPage.Configuration.allowsImmersiveEnvironments(WebPage.Configuration,Bool) set", "Void", "{ $0.allowsImmersiveEnvironments = $1 } as @MainActor @Sendable (inout WebPage.Configuration, Bool) -> Void", { $0.allowsImmersiveEnvironments = $1 } as @MainActor @Sendable (inout WebPage.Configuration, Bool) -> Void, главныйАктор: true)
        добавить("WebKit.WebPage.ImmersiveEnvironment.sourceFrame(WebPage.ImmersiveEnvironment)", "WebPage.FrameInfo", "{ $0.sourceFrame } as @MainActor @Sendable (WebPage.ImmersiveEnvironment) -> WebPage.FrameInfo", { $0.sourceFrame } as @MainActor @Sendable (WebPage.ImmersiveEnvironment) -> WebPage.FrameInfo, главныйАктор: true)
    }
}
