// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import WebKit

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыWebKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("WebKit.WKAudiovisualMediaTypes.rawValue(WKAudiovisualMediaTypes)", "UInt", "{ $0.rawValue } as @Sendable (WKAudiovisualMediaTypes) -> UInt", { $0.rawValue } as @Sendable (WKAudiovisualMediaTypes) -> UInt)
        добавить("WebKit.WKDialogResult.rawValue(WKDialogResult)", "Int", "{ $0.rawValue } as @Sendable (WKDialogResult) -> Int", { $0.rawValue } as @Sendable (WKDialogResult) -> Int)
        добавить("WebKit.WKDownload.PlaceholderPolicy.rawValue(WKDownload.PlaceholderPolicy)", "Int", "{ $0.rawValue } as @Sendable (WKDownload.PlaceholderPolicy) -> Int", { $0.rawValue } as @Sendable (WKDownload.PlaceholderPolicy) -> Int)
        добавить("WebKit.WKDownload.RedirectPolicy.rawValue(WKDownload.RedirectPolicy)", "Int", "{ $0.rawValue } as @Sendable (WKDownload.RedirectPolicy) -> Int", { $0.rawValue } as @Sendable (WKDownload.RedirectPolicy) -> Int)
        добавить("WebKit.WKError.Code.rawValue(WKError.Code)", "Int", "{ $0.rawValue } as @Sendable (WKError.Code) -> Int", { $0.rawValue } as @Sendable (WKError.Code) -> Int)
        добавить("WebKit.WKHTTPCookieStore.CookiePolicy.rawValue(WKHTTPCookieStore.CookiePolicy)", "Int", "{ $0.rawValue } as @Sendable (WKHTTPCookieStore.CookiePolicy) -> Int", { $0.rawValue } as @Sendable (WKHTTPCookieStore.CookiePolicy) -> Int)
        добавить("WebKit.WKMediaCaptureState.rawValue(WKMediaCaptureState)", "Int", "{ $0.rawValue } as @Sendable (WKMediaCaptureState) -> Int", { $0.rawValue } as @Sendable (WKMediaCaptureState) -> Int)
        добавить("WebKit.WKMediaCaptureType.rawValue(WKMediaCaptureType)", "Int", "{ $0.rawValue } as @Sendable (WKMediaCaptureType) -> Int", { $0.rawValue } as @Sendable (WKMediaCaptureType) -> Int)
        добавить("WebKit.WKMediaPlaybackState.rawValue(WKMediaPlaybackState)", "Int", "{ $0.rawValue } as @Sendable (WKMediaPlaybackState) -> Int", { $0.rawValue } as @Sendable (WKMediaPlaybackState) -> Int)
        добавить("WebKit.WKNavigationActionPolicy.rawValue(WKNavigationActionPolicy)", "Int", "{ $0.rawValue } as @Sendable (WKNavigationActionPolicy) -> Int", { $0.rawValue } as @Sendable (WKNavigationActionPolicy) -> Int)
        добавить("WebKit.WKNavigationResponsePolicy.rawValue(WKNavigationResponsePolicy)", "Int", "{ $0.rawValue } as @Sendable (WKNavigationResponsePolicy) -> Int", { $0.rawValue } as @Sendable (WKNavigationResponsePolicy) -> Int)
        добавить("WebKit.WKNavigationType.rawValue(WKNavigationType)", "Int", "{ $0.rawValue } as @Sendable (WKNavigationType) -> Int", { $0.rawValue } as @Sendable (WKNavigationType) -> Int)
        добавить("WebKit.WKPermissionDecision.rawValue(WKPermissionDecision)", "Int", "{ $0.rawValue } as @Sendable (WKPermissionDecision) -> Int", { $0.rawValue } as @Sendable (WKPermissionDecision) -> Int)
        добавить("WebKit.WKPreferences.InactiveSchedulingPolicy.rawValue(WKPreferences.InactiveSchedulingPolicy)", "Int", "{ $0.rawValue } as @Sendable (WKPreferences.InactiveSchedulingPolicy) -> Int", { $0.rawValue } as @Sendable (WKPreferences.InactiveSchedulingPolicy) -> Int)
        добавить("WebKit.WKSecurityRestrictionMode.rawValue(WKSecurityRestrictionMode)", "Int", "{ $0.rawValue } as @Sendable (WKSecurityRestrictionMode) -> Int", { $0.rawValue } as @Sendable (WKSecurityRestrictionMode) -> Int)
        добавить("WebKit.WKUserInterfaceDirectionPolicy.rawValue(WKUserInterfaceDirectionPolicy)", "Int", "{ $0.rawValue } as @Sendable (WKUserInterfaceDirectionPolicy) -> Int", { $0.rawValue } as @Sendable (WKUserInterfaceDirectionPolicy) -> Int)
        добавить("WebKit.WKUserScriptInjectionTime.rawValue(WKUserScriptInjectionTime)", "Int", "{ $0.rawValue } as @Sendable (WKUserScriptInjectionTime) -> Int", { $0.rawValue } as @Sendable (WKUserScriptInjectionTime) -> Int)
        добавить("WebKit.WKWebExtension.DataRecord.Error.Code.rawValue(WKWebExtension.DataRecord.Error.Code)", "Int", "{ $0.rawValue } as @Sendable (WKWebExtension.DataRecord.Error.Code) -> Int", { $0.rawValue } as @Sendable (WKWebExtension.DataRecord.Error.Code) -> Int)
        добавить("WebKit.WKWebExtension.DataType.rawValue(WKWebExtension.DataType)", "String", "{ $0.rawValue } as @Sendable (WKWebExtension.DataType) -> String", { $0.rawValue } as @Sendable (WKWebExtension.DataType) -> String)
        добавить("WebKit.WKWebExtension.Error.Code.rawValue(WKWebExtension.Error.Code)", "Int", "{ $0.rawValue } as @Sendable (WKWebExtension.Error.Code) -> Int", { $0.rawValue } as @Sendable (WKWebExtension.Error.Code) -> Int)
        добавить("WebKit.WKWebExtension.MatchPattern.Error.Code.rawValue(WKWebExtension.MatchPattern.Error.Code)", "Int", "{ $0.rawValue } as @Sendable (WKWebExtension.MatchPattern.Error.Code) -> Int", { $0.rawValue } as @Sendable (WKWebExtension.MatchPattern.Error.Code) -> Int)
        добавить("WebKit.WKWebExtension.MatchPattern.Options.rawValue(WKWebExtension.MatchPattern.Options)", "UInt", "{ $0.rawValue } as @Sendable (WKWebExtension.MatchPattern.Options) -> UInt", { $0.rawValue } as @Sendable (WKWebExtension.MatchPattern.Options) -> UInt)
        добавить("WebKit.WKWebExtension.MessagePort.Error.Code.rawValue(WKWebExtension.MessagePort.Error.Code)", "Int", "{ $0.rawValue } as @Sendable (WKWebExtension.MessagePort.Error.Code) -> Int", { $0.rawValue } as @Sendable (WKWebExtension.MessagePort.Error.Code) -> Int)
        добавить("WebKit.WKWebExtension.Permission.rawValue(WKWebExtension.Permission)", "String", "{ $0.rawValue } as @Sendable (WKWebExtension.Permission) -> String", { $0.rawValue } as @Sendable (WKWebExtension.Permission) -> String)
        добавить("WebKit.WKWebExtension.TabChangedProperties.rawValue(WKWebExtension.TabChangedProperties)", "UInt", "{ $0.rawValue } as @Sendable (WKWebExtension.TabChangedProperties) -> UInt", { $0.rawValue } as @Sendable (WKWebExtension.TabChangedProperties) -> UInt)
        добавить("WebKit.WKWebExtension.WindowState.rawValue(WKWebExtension.WindowState)", "Int", "{ $0.rawValue } as @Sendable (WKWebExtension.WindowState) -> Int", { $0.rawValue } as @Sendable (WKWebExtension.WindowState) -> Int)
        добавить("WebKit.WKWebExtension.WindowType.rawValue(WKWebExtension.WindowType)", "Int", "{ $0.rawValue } as @Sendable (WKWebExtension.WindowType) -> Int", { $0.rawValue } as @Sendable (WKWebExtension.WindowType) -> Int)
        добавить("WebKit.WKWebExtensionContext.Error.Code.rawValue(WKWebExtensionContext.Error.Code)", "Int", "{ $0.rawValue } as @Sendable (WKWebExtensionContext.Error.Code) -> Int", { $0.rawValue } as @Sendable (WKWebExtensionContext.Error.Code) -> Int)
        добавить("WebKit.WKWebExtensionContext.NotificationUserInfoKey.rawValue(WKWebExtensionContext.NotificationUserInfoKey)", "String", "{ $0.rawValue } as @Sendable (WKWebExtensionContext.NotificationUserInfoKey) -> String", { $0.rawValue } as @Sendable (WKWebExtensionContext.NotificationUserInfoKey) -> String)
        добавить("WebKit.WKWebExtensionContext.PermissionStatus.rawValue(WKWebExtensionContext.PermissionStatus)", "Int", "{ $0.rawValue } as @Sendable (WKWebExtensionContext.PermissionStatus) -> Int", { $0.rawValue } as @Sendable (WKWebExtensionContext.PermissionStatus) -> Int)
        добавить("WebKit.WKWebView.FullscreenState.rawValue(WKWebView.FullscreenState)", "Int", "{ $0.rawValue } as @Sendable (WKWebView.FullscreenState) -> Int", { $0.rawValue } as @Sendable (WKWebView.FullscreenState) -> Int)
        добавить("WebKit.WKWebViewDataType.rawValue(WKWebViewDataType)", "UInt", "{ $0.rawValue } as @Sendable (WKWebViewDataType) -> UInt", { $0.rawValue } as @Sendable (WKWebViewDataType) -> UInt)
        добавить("WebKit.WKWebpagePreferences.ContentMode.rawValue(WKWebpagePreferences.ContentMode)", "Int", "{ $0.rawValue } as @Sendable (WKWebpagePreferences.ContentMode) -> Int", { $0.rawValue } as @Sendable (WKWebpagePreferences.ContentMode) -> Int)
        добавить("WebKit.WKWebpagePreferences.UpgradeToHTTPSPolicy.rawValue(WKWebpagePreferences.UpgradeToHTTPSPolicy)", "Int", "{ $0.rawValue } as @Sendable (WKWebpagePreferences.UpgradeToHTTPSPolicy) -> Int", { $0.rawValue } as @Sendable (WKWebpagePreferences.UpgradeToHTTPSPolicy) -> Int)
    }
}
#endif
