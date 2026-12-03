// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import WebKit
@MainActor func часть19194(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKAudiovisualMediaTypes.all()", { WKAudiovisualMediaTypes.all } as @Sendable () -> WKAudiovisualMediaTypes)
    } else {
        try обработать("WebKit.WKAudiovisualMediaTypes.all()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKAudiovisualMediaTypes.rawValue(WKAudiovisualMediaTypes)", { $0.rawValue } as @Sendable (WKAudiovisualMediaTypes) -> UInt)
    } else {
        try обработать("WebKit.WKAudiovisualMediaTypes.rawValue(WKAudiovisualMediaTypes)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19197(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKAudiovisualMediaTypes.init(rawValue:UInt)", { WKAudiovisualMediaTypes(rawValue: $0) } as @Sendable (UInt) -> WKAudiovisualMediaTypes)
    } else {
        try обработать("WebKit.WKAudiovisualMediaTypes.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKAudiovisualMediaTypes.rawValue(WKAudiovisualMediaTypes)", { $0.rawValue } as @Sendable (WKAudiovisualMediaTypes) -> UInt)
    } else {
        try обработать("WebKit.WKAudiovisualMediaTypes.rawValue(WKAudiovisualMediaTypes)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19200(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKDialogResult.askAgain()", { WKDialogResult.askAgain } as @Sendable () -> WKDialogResult)
    } else {
        try обработать("WebKit.WKDialogResult.askAgain()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKDialogResult.rawValue(WKDialogResult)", { $0.rawValue } as @Sendable (WKDialogResult) -> Int)
    } else {
        try обработать("WebKit.WKDialogResult.rawValue(WKDialogResult)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19203(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKDialogResult.init(rawValue:Int)", { WKDialogResult(rawValue: $0) } as @Sendable (Int) -> WKDialogResult?)
    } else {
        try обработать("WebKit.WKDialogResult.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKDialogResult.rawValue(WKDialogResult)", { $0.rawValue } as @Sendable (WKDialogResult) -> Int)
    } else {
        try обработать("WebKit.WKDialogResult.rawValue(WKDialogResult)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19206(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKDownload.PlaceholderPolicy.disable()", { WKDownload.PlaceholderPolicy.disable } as @Sendable () -> WKDownload.PlaceholderPolicy)
    } else {
        try обработать("WebKit.WKDownload.PlaceholderPolicy.disable()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKDownload.PlaceholderPolicy.rawValue(WKDownload.PlaceholderPolicy)", { $0.rawValue } as @Sendable (WKDownload.PlaceholderPolicy) -> Int)
    } else {
        try обработать("WebKit.WKDownload.PlaceholderPolicy.rawValue(WKDownload.PlaceholderPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19209(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKDownload.PlaceholderPolicy.init(rawValue:Int)", { WKDownload.PlaceholderPolicy(rawValue: $0) } as @Sendable (Int) -> WKDownload.PlaceholderPolicy?)
    } else {
        try обработать("WebKit.WKDownload.PlaceholderPolicy.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKDownload.PlaceholderPolicy.rawValue(WKDownload.PlaceholderPolicy)", { $0.rawValue } as @Sendable (WKDownload.PlaceholderPolicy) -> Int)
    } else {
        try обработать("WebKit.WKDownload.PlaceholderPolicy.rawValue(WKDownload.PlaceholderPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19212(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKDownload.RedirectPolicy.allow()", { WKDownload.RedirectPolicy.allow } as @Sendable () -> WKDownload.RedirectPolicy)
    } else {
        try обработать("WebKit.WKDownload.RedirectPolicy.allow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKDownload.RedirectPolicy.rawValue(WKDownload.RedirectPolicy)", { $0.rawValue } as @Sendable (WKDownload.RedirectPolicy) -> Int)
    } else {
        try обработать("WebKit.WKDownload.RedirectPolicy.rawValue(WKDownload.RedirectPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19215(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKDownload.RedirectPolicy.init(rawValue:Int)", { WKDownload.RedirectPolicy(rawValue: $0) } as @Sendable (Int) -> WKDownload.RedirectPolicy?)
    } else {
        try обработать("WebKit.WKDownload.RedirectPolicy.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKDownload.RedirectPolicy.rawValue(WKDownload.RedirectPolicy)", { $0.rawValue } as @Sendable (WKDownload.RedirectPolicy) -> Int)
    } else {
        try обработать("WebKit.WKDownload.RedirectPolicy.rawValue(WKDownload.RedirectPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19218(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKError.Code.attributedStringContentFailedToLoad()", { WKError.Code.attributedStringContentFailedToLoad } as @Sendable () -> WKError.Code)
    } else {
        try обработать("WebKit.WKError.Code.attributedStringContentFailedToLoad()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKError.Code.rawValue(WKError.Code)", { $0.rawValue } as @Sendable (WKError.Code) -> Int)
    } else {
        try обработать("WebKit.WKError.Code.rawValue(WKError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19221(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKError.Code.init(rawValue:Int)", { WKError.Code(rawValue: $0) } as @Sendable (Int) -> WKError.Code?)
    } else {
        try обработать("WebKit.WKError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKError.Code.rawValue(WKError.Code)", { $0.rawValue } as @Sendable (WKError.Code) -> Int)
    } else {
        try обработать("WebKit.WKError.Code.rawValue(WKError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19224(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKHTTPCookieStore.CookiePolicy.allow()", { WKHTTPCookieStore.CookiePolicy.allow } as @Sendable () -> WKHTTPCookieStore.CookiePolicy)
    } else {
        try обработать("WebKit.WKHTTPCookieStore.CookiePolicy.allow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKHTTPCookieStore.CookiePolicy.rawValue(WKHTTPCookieStore.CookiePolicy)", { $0.rawValue } as @Sendable (WKHTTPCookieStore.CookiePolicy) -> Int)
    } else {
        try обработать("WebKit.WKHTTPCookieStore.CookiePolicy.rawValue(WKHTTPCookieStore.CookiePolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19227(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKHTTPCookieStore.CookiePolicy.init(rawValue:Int)", { WKHTTPCookieStore.CookiePolicy(rawValue: $0) } as @Sendable (Int) -> WKHTTPCookieStore.CookiePolicy?)
    } else {
        try обработать("WebKit.WKHTTPCookieStore.CookiePolicy.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKHTTPCookieStore.CookiePolicy.rawValue(WKHTTPCookieStore.CookiePolicy)", { $0.rawValue } as @Sendable (WKHTTPCookieStore.CookiePolicy) -> Int)
    } else {
        try обработать("WebKit.WKHTTPCookieStore.CookiePolicy.rawValue(WKHTTPCookieStore.CookiePolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19230(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKMediaCaptureState.active()", { WKMediaCaptureState.active } as @Sendable () -> WKMediaCaptureState)
    } else {
        try обработать("WebKit.WKMediaCaptureState.active()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKMediaCaptureState.rawValue(WKMediaCaptureState)", { $0.rawValue } as @Sendable (WKMediaCaptureState) -> Int)
    } else {
        try обработать("WebKit.WKMediaCaptureState.rawValue(WKMediaCaptureState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19233(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKMediaCaptureState.init(rawValue:Int)", { WKMediaCaptureState(rawValue: $0) } as @Sendable (Int) -> WKMediaCaptureState?)
    } else {
        try обработать("WebKit.WKMediaCaptureState.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKMediaCaptureState.rawValue(WKMediaCaptureState)", { $0.rawValue } as @Sendable (WKMediaCaptureState) -> Int)
    } else {
        try обработать("WebKit.WKMediaCaptureState.rawValue(WKMediaCaptureState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19236(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKMediaCaptureType.camera()", { WKMediaCaptureType.camera } as @Sendable () -> WKMediaCaptureType)
    } else {
        try обработать("WebKit.WKMediaCaptureType.camera()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKMediaCaptureType.rawValue(WKMediaCaptureType)", { $0.rawValue } as @Sendable (WKMediaCaptureType) -> Int)
    } else {
        try обработать("WebKit.WKMediaCaptureType.rawValue(WKMediaCaptureType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19239(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKMediaCaptureType.init(rawValue:Int)", { WKMediaCaptureType(rawValue: $0) } as @Sendable (Int) -> WKMediaCaptureType?)
    } else {
        try обработать("WebKit.WKMediaCaptureType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKMediaCaptureType.rawValue(WKMediaCaptureType)", { $0.rawValue } as @Sendable (WKMediaCaptureType) -> Int)
    } else {
        try обработать("WebKit.WKMediaCaptureType.rawValue(WKMediaCaptureType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19242(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKMediaPlaybackState.none()", { WKMediaPlaybackState.none } as @Sendable () -> WKMediaPlaybackState)
    } else {
        try обработать("WebKit.WKMediaPlaybackState.none()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKMediaPlaybackState.rawValue(WKMediaPlaybackState)", { $0.rawValue } as @Sendable (WKMediaPlaybackState) -> Int)
    } else {
        try обработать("WebKit.WKMediaPlaybackState.rawValue(WKMediaPlaybackState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19245(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKMediaPlaybackState.init(rawValue:Int)", { WKMediaPlaybackState(rawValue: $0) } as @Sendable (Int) -> WKMediaPlaybackState?)
    } else {
        try обработать("WebKit.WKMediaPlaybackState.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKMediaPlaybackState.rawValue(WKMediaPlaybackState)", { $0.rawValue } as @Sendable (WKMediaPlaybackState) -> Int)
    } else {
        try обработать("WebKit.WKMediaPlaybackState.rawValue(WKMediaPlaybackState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19248(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKNavigationActionPolicy.allow()", { WKNavigationActionPolicy.allow } as @Sendable () -> WKNavigationActionPolicy)
    } else {
        try обработать("WebKit.WKNavigationActionPolicy.allow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKNavigationActionPolicy.rawValue(WKNavigationActionPolicy)", { $0.rawValue } as @Sendable (WKNavigationActionPolicy) -> Int)
    } else {
        try обработать("WebKit.WKNavigationActionPolicy.rawValue(WKNavigationActionPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19251(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKNavigationActionPolicy.init(rawValue:Int)", { WKNavigationActionPolicy(rawValue: $0) } as @Sendable (Int) -> WKNavigationActionPolicy?)
    } else {
        try обработать("WebKit.WKNavigationActionPolicy.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKNavigationActionPolicy.rawValue(WKNavigationActionPolicy)", { $0.rawValue } as @Sendable (WKNavigationActionPolicy) -> Int)
    } else {
        try обработать("WebKit.WKNavigationActionPolicy.rawValue(WKNavigationActionPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19254(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKNavigationResponsePolicy.allow()", { WKNavigationResponsePolicy.allow } as @Sendable () -> WKNavigationResponsePolicy)
    } else {
        try обработать("WebKit.WKNavigationResponsePolicy.allow()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKNavigationResponsePolicy.rawValue(WKNavigationResponsePolicy)", { $0.rawValue } as @Sendable (WKNavigationResponsePolicy) -> Int)
    } else {
        try обработать("WebKit.WKNavigationResponsePolicy.rawValue(WKNavigationResponsePolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19257(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKNavigationResponsePolicy.init(rawValue:Int)", { WKNavigationResponsePolicy(rawValue: $0) } as @Sendable (Int) -> WKNavigationResponsePolicy?)
    } else {
        try обработать("WebKit.WKNavigationResponsePolicy.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKNavigationResponsePolicy.rawValue(WKNavigationResponsePolicy)", { $0.rawValue } as @Sendable (WKNavigationResponsePolicy) -> Int)
    } else {
        try обработать("WebKit.WKNavigationResponsePolicy.rawValue(WKNavigationResponsePolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19260(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKNavigationType.backForward()", { WKNavigationType.backForward } as @Sendable () -> WKNavigationType)
    } else {
        try обработать("WebKit.WKNavigationType.backForward()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKNavigationType.rawValue(WKNavigationType)", { $0.rawValue } as @Sendable (WKNavigationType) -> Int)
    } else {
        try обработать("WebKit.WKNavigationType.rawValue(WKNavigationType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19263(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKNavigationType.init(rawValue:Int)", { WKNavigationType(rawValue: $0) } as @Sendable (Int) -> WKNavigationType?)
    } else {
        try обработать("WebKit.WKNavigationType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKNavigationType.rawValue(WKNavigationType)", { $0.rawValue } as @Sendable (WKNavigationType) -> Int)
    } else {
        try обработать("WebKit.WKNavigationType.rawValue(WKNavigationType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19266(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKPermissionDecision.deny()", { WKPermissionDecision.deny } as @Sendable () -> WKPermissionDecision)
    } else {
        try обработать("WebKit.WKPermissionDecision.deny()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKPermissionDecision.rawValue(WKPermissionDecision)", { $0.rawValue } as @Sendable (WKPermissionDecision) -> Int)
    } else {
        try обработать("WebKit.WKPermissionDecision.rawValue(WKPermissionDecision)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19269(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKPermissionDecision.init(rawValue:Int)", { WKPermissionDecision(rawValue: $0) } as @Sendable (Int) -> WKPermissionDecision?)
    } else {
        try обработать("WebKit.WKPermissionDecision.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKPermissionDecision.rawValue(WKPermissionDecision)", { $0.rawValue } as @Sendable (WKPermissionDecision) -> Int)
    } else {
        try обработать("WebKit.WKPermissionDecision.rawValue(WKPermissionDecision)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19272(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKPreferences.InactiveSchedulingPolicy.none()", { WKPreferences.InactiveSchedulingPolicy.none } as @Sendable () -> WKPreferences.InactiveSchedulingPolicy)
    } else {
        try обработать("WebKit.WKPreferences.InactiveSchedulingPolicy.none()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKPreferences.InactiveSchedulingPolicy.rawValue(WKPreferences.InactiveSchedulingPolicy)", { $0.rawValue } as @Sendable (WKPreferences.InactiveSchedulingPolicy) -> Int)
    } else {
        try обработать("WebKit.WKPreferences.InactiveSchedulingPolicy.rawValue(WKPreferences.InactiveSchedulingPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19275(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKPreferences.InactiveSchedulingPolicy.init(rawValue:Int)", { WKPreferences.InactiveSchedulingPolicy(rawValue: $0) } as @Sendable (Int) -> WKPreferences.InactiveSchedulingPolicy?)
    } else {
        try обработать("WebKit.WKPreferences.InactiveSchedulingPolicy.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKPreferences.InactiveSchedulingPolicy.rawValue(WKPreferences.InactiveSchedulingPolicy)", { $0.rawValue } as @Sendable (WKPreferences.InactiveSchedulingPolicy) -> Int)
    } else {
        try обработать("WebKit.WKPreferences.InactiveSchedulingPolicy.rawValue(WKPreferences.InactiveSchedulingPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19278(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKSecurityRestrictionMode.lockdown()", { WKSecurityRestrictionMode.lockdown } as @Sendable () -> WKSecurityRestrictionMode)
    } else {
        try обработать("WebKit.WKSecurityRestrictionMode.lockdown()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKSecurityRestrictionMode.rawValue(WKSecurityRestrictionMode)", { $0.rawValue } as @Sendable (WKSecurityRestrictionMode) -> Int)
    } else {
        try обработать("WebKit.WKSecurityRestrictionMode.rawValue(WKSecurityRestrictionMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19281(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKSecurityRestrictionMode.init(rawValue:Int)", { WKSecurityRestrictionMode(rawValue: $0) } as @Sendable (Int) -> WKSecurityRestrictionMode?)
    } else {
        try обработать("WebKit.WKSecurityRestrictionMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKSecurityRestrictionMode.rawValue(WKSecurityRestrictionMode)", { $0.rawValue } as @Sendable (WKSecurityRestrictionMode) -> Int)
    } else {
        try обработать("WebKit.WKSecurityRestrictionMode.rawValue(WKSecurityRestrictionMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19284(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKUserInterfaceDirectionPolicy.content()", { WKUserInterfaceDirectionPolicy.content } as @Sendable () -> WKUserInterfaceDirectionPolicy)
    } else {
        try обработать("WebKit.WKUserInterfaceDirectionPolicy.content()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKUserInterfaceDirectionPolicy.rawValue(WKUserInterfaceDirectionPolicy)", { $0.rawValue } as @Sendable (WKUserInterfaceDirectionPolicy) -> Int)
    } else {
        try обработать("WebKit.WKUserInterfaceDirectionPolicy.rawValue(WKUserInterfaceDirectionPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19287(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKUserInterfaceDirectionPolicy.init(rawValue:Int)", { WKUserInterfaceDirectionPolicy(rawValue: $0) } as @Sendable (Int) -> WKUserInterfaceDirectionPolicy?)
    } else {
        try обработать("WebKit.WKUserInterfaceDirectionPolicy.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKUserInterfaceDirectionPolicy.rawValue(WKUserInterfaceDirectionPolicy)", { $0.rawValue } as @Sendable (WKUserInterfaceDirectionPolicy) -> Int)
    } else {
        try обработать("WebKit.WKUserInterfaceDirectionPolicy.rawValue(WKUserInterfaceDirectionPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19290(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKUserScriptInjectionTime.atDocumentEnd()", { WKUserScriptInjectionTime.atDocumentEnd } as @Sendable () -> WKUserScriptInjectionTime)
    } else {
        try обработать("WebKit.WKUserScriptInjectionTime.atDocumentEnd()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKUserScriptInjectionTime.rawValue(WKUserScriptInjectionTime)", { $0.rawValue } as @Sendable (WKUserScriptInjectionTime) -> Int)
    } else {
        try обработать("WebKit.WKUserScriptInjectionTime.rawValue(WKUserScriptInjectionTime)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19293(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKUserScriptInjectionTime.init(rawValue:Int)", { WKUserScriptInjectionTime(rawValue: $0) } as @Sendable (Int) -> WKUserScriptInjectionTime?)
    } else {
        try обработать("WebKit.WKUserScriptInjectionTime.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKUserScriptInjectionTime.rawValue(WKUserScriptInjectionTime)", { $0.rawValue } as @Sendable (WKUserScriptInjectionTime) -> Int)
    } else {
        try обработать("WebKit.WKUserScriptInjectionTime.rawValue(WKUserScriptInjectionTime)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19296(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.DataRecord.Error.Code.localStorageFailed()", { WKWebExtension.DataRecord.Error.Code.localStorageFailed } as @Sendable () -> WKWebExtension.DataRecord.Error.Code)
    } else {
        try обработать("WebKit.WKWebExtension.DataRecord.Error.Code.localStorageFailed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.DataRecord.Error.Code.rawValue(WKWebExtension.DataRecord.Error.Code)", { $0.rawValue } as @Sendable (WKWebExtension.DataRecord.Error.Code) -> Int)
    } else {
        try обработать("WebKit.WKWebExtension.DataRecord.Error.Code.rawValue(WKWebExtension.DataRecord.Error.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19299(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.DataRecord.Error.Code.init(rawValue:Int)", { WKWebExtension.DataRecord.Error.Code(rawValue: $0) } as @Sendable (Int) -> WKWebExtension.DataRecord.Error.Code?)
    } else {
        try обработать("WebKit.WKWebExtension.DataRecord.Error.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.DataRecord.Error.Code.rawValue(WKWebExtension.DataRecord.Error.Code)", { $0.rawValue } as @Sendable (WKWebExtension.DataRecord.Error.Code) -> Int)
    } else {
        try обработать("WebKit.WKWebExtension.DataRecord.Error.Code.rawValue(WKWebExtension.DataRecord.Error.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19302(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.DataType.local()", { WKWebExtension.DataType.local } as @Sendable () -> WKWebExtension.DataType)
    } else {
        try обработать("WebKit.WKWebExtension.DataType.local()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.DataType.rawValue(WKWebExtension.DataType)", { $0.rawValue } as @Sendable (WKWebExtension.DataType) -> String)
    } else {
        try обработать("WebKit.WKWebExtension.DataType.rawValue(WKWebExtension.DataType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19305(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.DataType.init(rawValue:String)", { WKWebExtension.DataType(rawValue: $0) } as @Sendable (String) -> WKWebExtension.DataType)
    } else {
        try обработать("WebKit.WKWebExtension.DataType.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.DataType.rawValue(WKWebExtension.DataType)", { $0.rawValue } as @Sendable (WKWebExtension.DataType) -> String)
    } else {
        try обработать("WebKit.WKWebExtension.DataType.rawValue(WKWebExtension.DataType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19308(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.Error.Code.invalidArchive()", { WKWebExtension.Error.Code.invalidArchive } as @Sendable () -> WKWebExtension.Error.Code)
    } else {
        try обработать("WebKit.WKWebExtension.Error.Code.invalidArchive()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.Error.Code.rawValue(WKWebExtension.Error.Code)", { $0.rawValue } as @Sendable (WKWebExtension.Error.Code) -> Int)
    } else {
        try обработать("WebKit.WKWebExtension.Error.Code.rawValue(WKWebExtension.Error.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19311(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.Error.Code.init(rawValue:Int)", { WKWebExtension.Error.Code(rawValue: $0) } as @Sendable (Int) -> WKWebExtension.Error.Code?)
    } else {
        try обработать("WebKit.WKWebExtension.Error.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.Error.Code.rawValue(WKWebExtension.Error.Code)", { $0.rawValue } as @Sendable (WKWebExtension.Error.Code) -> Int)
    } else {
        try обработать("WebKit.WKWebExtension.Error.Code.rawValue(WKWebExtension.Error.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19314(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.MatchPattern.Error.Code.invalidHost()", { WKWebExtension.MatchPattern.Error.Code.invalidHost } as @Sendable () -> WKWebExtension.MatchPattern.Error.Code)
    } else {
        try обработать("WebKit.WKWebExtension.MatchPattern.Error.Code.invalidHost()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.MatchPattern.Error.Code.rawValue(WKWebExtension.MatchPattern.Error.Code)", { $0.rawValue } as @Sendable (WKWebExtension.MatchPattern.Error.Code) -> Int)
    } else {
        try обработать("WebKit.WKWebExtension.MatchPattern.Error.Code.rawValue(WKWebExtension.MatchPattern.Error.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19317(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.MatchPattern.Error.Code.init(rawValue:Int)", { WKWebExtension.MatchPattern.Error.Code(rawValue: $0) } as @Sendable (Int) -> WKWebExtension.MatchPattern.Error.Code?)
    } else {
        try обработать("WebKit.WKWebExtension.MatchPattern.Error.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.MatchPattern.Error.Code.rawValue(WKWebExtension.MatchPattern.Error.Code)", { $0.rawValue } as @Sendable (WKWebExtension.MatchPattern.Error.Code) -> Int)
    } else {
        try обработать("WebKit.WKWebExtension.MatchPattern.Error.Code.rawValue(WKWebExtension.MatchPattern.Error.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19320(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.MatchPattern.Options.ignorePaths()", { WKWebExtension.MatchPattern.Options.ignorePaths } as @Sendable () -> WKWebExtension.MatchPattern.Options)
    } else {
        try обработать("WebKit.WKWebExtension.MatchPattern.Options.ignorePaths()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.MatchPattern.Options.rawValue(WKWebExtension.MatchPattern.Options)", { $0.rawValue } as @Sendable (WKWebExtension.MatchPattern.Options) -> UInt)
    } else {
        try обработать("WebKit.WKWebExtension.MatchPattern.Options.rawValue(WKWebExtension.MatchPattern.Options)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19323(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.MatchPattern.Options.init(rawValue:UInt)", { WKWebExtension.MatchPattern.Options(rawValue: $0) } as @Sendable (UInt) -> WKWebExtension.MatchPattern.Options)
    } else {
        try обработать("WebKit.WKWebExtension.MatchPattern.Options.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.MatchPattern.Options.rawValue(WKWebExtension.MatchPattern.Options)", { $0.rawValue } as @Sendable (WKWebExtension.MatchPattern.Options) -> UInt)
    } else {
        try обработать("WebKit.WKWebExtension.MatchPattern.Options.rawValue(WKWebExtension.MatchPattern.Options)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19326(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.MessagePort.Error.Code.messageInvalid()", { WKWebExtension.MessagePort.Error.Code.messageInvalid } as @Sendable () -> WKWebExtension.MessagePort.Error.Code)
    } else {
        try обработать("WebKit.WKWebExtension.MessagePort.Error.Code.messageInvalid()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.MessagePort.Error.Code.rawValue(WKWebExtension.MessagePort.Error.Code)", { $0.rawValue } as @Sendable (WKWebExtension.MessagePort.Error.Code) -> Int)
    } else {
        try обработать("WebKit.WKWebExtension.MessagePort.Error.Code.rawValue(WKWebExtension.MessagePort.Error.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19329(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.MessagePort.Error.Code.init(rawValue:Int)", { WKWebExtension.MessagePort.Error.Code(rawValue: $0) } as @Sendable (Int) -> WKWebExtension.MessagePort.Error.Code?)
    } else {
        try обработать("WebKit.WKWebExtension.MessagePort.Error.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.MessagePort.Error.Code.rawValue(WKWebExtension.MessagePort.Error.Code)", { $0.rawValue } as @Sendable (WKWebExtension.MessagePort.Error.Code) -> Int)
    } else {
        try обработать("WebKit.WKWebExtension.MessagePort.Error.Code.rawValue(WKWebExtension.MessagePort.Error.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19332(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.Permission.activeTab()", { WKWebExtension.Permission.activeTab } as @Sendable () -> WKWebExtension.Permission)
    } else {
        try обработать("WebKit.WKWebExtension.Permission.activeTab()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.Permission.rawValue(WKWebExtension.Permission)", { $0.rawValue } as @Sendable (WKWebExtension.Permission) -> String)
    } else {
        try обработать("WebKit.WKWebExtension.Permission.rawValue(WKWebExtension.Permission)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19335(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.Permission.init(rawValue:String)", { WKWebExtension.Permission(rawValue: $0) } as @Sendable (String) -> WKWebExtension.Permission)
    } else {
        try обработать("WebKit.WKWebExtension.Permission.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.Permission.rawValue(WKWebExtension.Permission)", { $0.rawValue } as @Sendable (WKWebExtension.Permission) -> String)
    } else {
        try обработать("WebKit.WKWebExtension.Permission.rawValue(WKWebExtension.Permission)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19338(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.TabChangedProperties.URL()", { WKWebExtension.TabChangedProperties.URL } as @Sendable () -> WKWebExtension.TabChangedProperties)
    } else {
        try обработать("WebKit.WKWebExtension.TabChangedProperties.URL()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.TabChangedProperties.rawValue(WKWebExtension.TabChangedProperties)", { $0.rawValue } as @Sendable (WKWebExtension.TabChangedProperties) -> UInt)
    } else {
        try обработать("WebKit.WKWebExtension.TabChangedProperties.rawValue(WKWebExtension.TabChangedProperties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19341(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.TabChangedProperties.init(rawValue:UInt)", { WKWebExtension.TabChangedProperties(rawValue: $0) } as @Sendable (UInt) -> WKWebExtension.TabChangedProperties)
    } else {
        try обработать("WebKit.WKWebExtension.TabChangedProperties.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.TabChangedProperties.rawValue(WKWebExtension.TabChangedProperties)", { $0.rawValue } as @Sendable (WKWebExtension.TabChangedProperties) -> UInt)
    } else {
        try обработать("WebKit.WKWebExtension.TabChangedProperties.rawValue(WKWebExtension.TabChangedProperties)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19344(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.WindowState.fullscreen()", { WKWebExtension.WindowState.fullscreen } as @Sendable () -> WKWebExtension.WindowState)
    } else {
        try обработать("WebKit.WKWebExtension.WindowState.fullscreen()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.WindowState.rawValue(WKWebExtension.WindowState)", { $0.rawValue } as @Sendable (WKWebExtension.WindowState) -> Int)
    } else {
        try обработать("WebKit.WKWebExtension.WindowState.rawValue(WKWebExtension.WindowState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19347(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.WindowState.init(rawValue:Int)", { WKWebExtension.WindowState(rawValue: $0) } as @Sendable (Int) -> WKWebExtension.WindowState?)
    } else {
        try обработать("WebKit.WKWebExtension.WindowState.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.WindowState.rawValue(WKWebExtension.WindowState)", { $0.rawValue } as @Sendable (WKWebExtension.WindowState) -> Int)
    } else {
        try обработать("WebKit.WKWebExtension.WindowState.rawValue(WKWebExtension.WindowState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19350(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.WindowType.normal()", { WKWebExtension.WindowType.normal } as @Sendable () -> WKWebExtension.WindowType)
    } else {
        try обработать("WebKit.WKWebExtension.WindowType.normal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.WindowType.rawValue(WKWebExtension.WindowType)", { $0.rawValue } as @Sendable (WKWebExtension.WindowType) -> Int)
    } else {
        try обработать("WebKit.WKWebExtension.WindowType.rawValue(WKWebExtension.WindowType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19353(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.WindowType.init(rawValue:Int)", { WKWebExtension.WindowType(rawValue: $0) } as @Sendable (Int) -> WKWebExtension.WindowType?)
    } else {
        try обработать("WebKit.WKWebExtension.WindowType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtension.WindowType.rawValue(WKWebExtension.WindowType)", { $0.rawValue } as @Sendable (WKWebExtension.WindowType) -> Int)
    } else {
        try обработать("WebKit.WKWebExtension.WindowType.rawValue(WKWebExtension.WindowType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19356(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtensionContext.Error.Code.alreadyLoaded()", { WKWebExtensionContext.Error.Code.alreadyLoaded } as @Sendable () -> WKWebExtensionContext.Error.Code)
    } else {
        try обработать("WebKit.WKWebExtensionContext.Error.Code.alreadyLoaded()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtensionContext.Error.Code.rawValue(WKWebExtensionContext.Error.Code)", { $0.rawValue } as @Sendable (WKWebExtensionContext.Error.Code) -> Int)
    } else {
        try обработать("WebKit.WKWebExtensionContext.Error.Code.rawValue(WKWebExtensionContext.Error.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19359(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtensionContext.Error.Code.init(rawValue:Int)", { WKWebExtensionContext.Error.Code(rawValue: $0) } as @Sendable (Int) -> WKWebExtensionContext.Error.Code?)
    } else {
        try обработать("WebKit.WKWebExtensionContext.Error.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtensionContext.Error.Code.rawValue(WKWebExtensionContext.Error.Code)", { $0.rawValue } as @Sendable (WKWebExtensionContext.Error.Code) -> Int)
    } else {
        try обработать("WebKit.WKWebExtensionContext.Error.Code.rawValue(WKWebExtensionContext.Error.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19362(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtensionContext.NotificationUserInfoKey.matchPatterns()", { WKWebExtensionContext.NotificationUserInfoKey.matchPatterns } as @Sendable () -> WKWebExtensionContext.NotificationUserInfoKey)
    } else {
        try обработать("WebKit.WKWebExtensionContext.NotificationUserInfoKey.matchPatterns()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtensionContext.NotificationUserInfoKey.rawValue(WKWebExtensionContext.NotificationUserInfoKey)", { $0.rawValue } as @Sendable (WKWebExtensionContext.NotificationUserInfoKey) -> String)
    } else {
        try обработать("WebKit.WKWebExtensionContext.NotificationUserInfoKey.rawValue(WKWebExtensionContext.NotificationUserInfoKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19365(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtensionContext.NotificationUserInfoKey.init(rawValue:String)", { WKWebExtensionContext.NotificationUserInfoKey(rawValue: $0) } as @Sendable (String) -> WKWebExtensionContext.NotificationUserInfoKey)
    } else {
        try обработать("WebKit.WKWebExtensionContext.NotificationUserInfoKey.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtensionContext.NotificationUserInfoKey.rawValue(WKWebExtensionContext.NotificationUserInfoKey)", { $0.rawValue } as @Sendable (WKWebExtensionContext.NotificationUserInfoKey) -> String)
    } else {
        try обработать("WebKit.WKWebExtensionContext.NotificationUserInfoKey.rawValue(WKWebExtensionContext.NotificationUserInfoKey)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19368(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtensionContext.PermissionStatus.deniedExplicitly()", { WKWebExtensionContext.PermissionStatus.deniedExplicitly } as @Sendable () -> WKWebExtensionContext.PermissionStatus)
    } else {
        try обработать("WebKit.WKWebExtensionContext.PermissionStatus.deniedExplicitly()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtensionContext.PermissionStatus.rawValue(WKWebExtensionContext.PermissionStatus)", { $0.rawValue } as @Sendable (WKWebExtensionContext.PermissionStatus) -> Int)
    } else {
        try обработать("WebKit.WKWebExtensionContext.PermissionStatus.rawValue(WKWebExtensionContext.PermissionStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19371(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtensionContext.PermissionStatus.init(rawValue:Int)", { WKWebExtensionContext.PermissionStatus(rawValue: $0) } as @Sendable (Int) -> WKWebExtensionContext.PermissionStatus?)
    } else {
        try обработать("WebKit.WKWebExtensionContext.PermissionStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebExtensionContext.PermissionStatus.rawValue(WKWebExtensionContext.PermissionStatus)", { $0.rawValue } as @Sendable (WKWebExtensionContext.PermissionStatus) -> Int)
    } else {
        try обработать("WebKit.WKWebExtensionContext.PermissionStatus.rawValue(WKWebExtensionContext.PermissionStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19374(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebView.FullscreenState.enteringFullscreen()", { WKWebView.FullscreenState.enteringFullscreen } as @Sendable () -> WKWebView.FullscreenState)
    } else {
        try обработать("WebKit.WKWebView.FullscreenState.enteringFullscreen()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebView.FullscreenState.rawValue(WKWebView.FullscreenState)", { $0.rawValue } as @Sendable (WKWebView.FullscreenState) -> Int)
    } else {
        try обработать("WebKit.WKWebView.FullscreenState.rawValue(WKWebView.FullscreenState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19377(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebView.FullscreenState.init(rawValue:Int)", { WKWebView.FullscreenState(rawValue: $0) } as @Sendable (Int) -> WKWebView.FullscreenState?)
    } else {
        try обработать("WebKit.WKWebView.FullscreenState.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebView.FullscreenState.rawValue(WKWebView.FullscreenState)", { $0.rawValue } as @Sendable (WKWebView.FullscreenState) -> Int)
    } else {
        try обработать("WebKit.WKWebView.FullscreenState.rawValue(WKWebView.FullscreenState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19380(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebViewDataType.sessionStorage()", { WKWebViewDataType.sessionStorage } as @Sendable () -> WKWebViewDataType)
    } else {
        try обработать("WebKit.WKWebViewDataType.sessionStorage()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebViewDataType.rawValue(WKWebViewDataType)", { $0.rawValue } as @Sendable (WKWebViewDataType) -> UInt)
    } else {
        try обработать("WebKit.WKWebViewDataType.rawValue(WKWebViewDataType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19383(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebViewDataType.init(rawValue:UInt)", { WKWebViewDataType(rawValue: $0) } as @Sendable (UInt) -> WKWebViewDataType)
    } else {
        try обработать("WebKit.WKWebViewDataType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebViewDataType.rawValue(WKWebViewDataType)", { $0.rawValue } as @Sendable (WKWebViewDataType) -> UInt)
    } else {
        try обработать("WebKit.WKWebViewDataType.rawValue(WKWebViewDataType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19386(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebpagePreferences.ContentMode.desktop()", { WKWebpagePreferences.ContentMode.desktop } as @Sendable () -> WKWebpagePreferences.ContentMode)
    } else {
        try обработать("WebKit.WKWebpagePreferences.ContentMode.desktop()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebpagePreferences.ContentMode.rawValue(WKWebpagePreferences.ContentMode)", { $0.rawValue } as @Sendable (WKWebpagePreferences.ContentMode) -> Int)
    } else {
        try обработать("WebKit.WKWebpagePreferences.ContentMode.rawValue(WKWebpagePreferences.ContentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19389(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebpagePreferences.ContentMode.init(rawValue:Int)", { WKWebpagePreferences.ContentMode(rawValue: $0) } as @Sendable (Int) -> WKWebpagePreferences.ContentMode?)
    } else {
        try обработать("WebKit.WKWebpagePreferences.ContentMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebpagePreferences.ContentMode.rawValue(WKWebpagePreferences.ContentMode)", { $0.rawValue } as @Sendable (WKWebpagePreferences.ContentMode) -> Int)
    } else {
        try обработать("WebKit.WKWebpagePreferences.ContentMode.rawValue(WKWebpagePreferences.ContentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19392(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebpagePreferences.UpgradeToHTTPSPolicy.automaticFallbackToHTTP()", { WKWebpagePreferences.UpgradeToHTTPSPolicy.automaticFallbackToHTTP } as @Sendable () -> WKWebpagePreferences.UpgradeToHTTPSPolicy)
    } else {
        try обработать("WebKit.WKWebpagePreferences.UpgradeToHTTPSPolicy.automaticFallbackToHTTP()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebpagePreferences.UpgradeToHTTPSPolicy.rawValue(WKWebpagePreferences.UpgradeToHTTPSPolicy)", { $0.rawValue } as @Sendable (WKWebpagePreferences.UpgradeToHTTPSPolicy) -> Int)
    } else {
        try обработать("WebKit.WKWebpagePreferences.UpgradeToHTTPSPolicy.rawValue(WKWebpagePreferences.UpgradeToHTTPSPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19395(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebpagePreferences.UpgradeToHTTPSPolicy.init(rawValue:Int)", { WKWebpagePreferences.UpgradeToHTTPSPolicy(rawValue: $0) } as @Sendable (Int) -> WKWebpagePreferences.UpgradeToHTTPSPolicy?)
    } else {
        try обработать("WebKit.WKWebpagePreferences.UpgradeToHTTPSPolicy.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WKWebpagePreferences.UpgradeToHTTPSPolicy.rawValue(WKWebpagePreferences.UpgradeToHTTPSPolicy)", { $0.rawValue } as @Sendable (WKWebpagePreferences.UpgradeToHTTPSPolicy) -> Int)
    } else {
        try обработать("WebKit.WKWebpagePreferences.UpgradeToHTTPSPolicy.rawValue(WKWebpagePreferences.UpgradeToHTTPSPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19398(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WebPage.CSSMediaType.all()", { WebPage.CSSMediaType.all } as @Sendable () -> WebPage.CSSMediaType)
    } else {
        try обработать("WebKit.WebPage.CSSMediaType.all()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WebPage.CSSMediaType.rawValue(WebPage.CSSMediaType)", { $0.rawValue } as @Sendable (WebPage.CSSMediaType) -> String)
    } else {
        try обработать("WebKit.WebPage.CSSMediaType.rawValue(WebPage.CSSMediaType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть19401(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WebPage.CSSMediaType.init(rawValue:String)", { WebPage.CSSMediaType(rawValue: $0) } as @Sendable (String) -> WebPage.CSSMediaType)
    } else {
        try обработать("WebKit.WebPage.CSSMediaType.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "WebKit.WebPage.CSSMediaType.rawValue(WebPage.CSSMediaType)", { $0.rawValue } as @Sendable (WebPage.CSSMediaType) -> String)
    } else {
        try обработать("WebKit.WebPage.CSSMediaType.rawValue(WebPage.CSSMediaType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
