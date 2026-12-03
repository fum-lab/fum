// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SwiftUI
import WebKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б3660780cf9063a0c9858db9d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WebKit.WebView.ActivatedElementInfo.!=(WebView.ActivatedElementInfo,WebView.ActivatedElementInfo)", "Bool", "{ $0 != $1 } as @Sendable (WebView.ActivatedElementInfo, WebView.ActivatedElementInfo) -> Bool", { $0 != $1 } as @Sendable (WebView.ActivatedElementInfo, WebView.ActivatedElementInfo) -> Bool, зависимости: ["SwiftUI"])
        добавить("WebKit.WebView.ActivatedElementInfo.==(WebView.ActivatedElementInfo,WebView.ActivatedElementInfo)", "Bool", "{ $0 == $1 } as @Sendable (WebView.ActivatedElementInfo, WebView.ActivatedElementInfo) -> Bool", { $0 == $1 } as @Sendable (WebView.ActivatedElementInfo, WebView.ActivatedElementInfo) -> Bool, зависимости: ["SwiftUI"])
        добавить("WebKit.WebView.ActivatedElementInfo.hashValue(WebView.ActivatedElementInfo)", "Int", "{ $0.hashValue } as @Sendable (WebView.ActivatedElementInfo) -> Int", { $0.hashValue } as @Sendable (WebView.ActivatedElementInfo) -> Int, зависимости: ["SwiftUI"])
        добавить("WebKit.WebView.ActivatedElementInfo.linkURL(WebView.ActivatedElementInfo)", "Foundation.URL?", "{ $0.linkURL } as @Sendable (WebView.ActivatedElementInfo) -> Foundation.URL?", { $0.linkURL } as @Sendable (WebView.ActivatedElementInfo) -> Foundation.URL?, зависимости: ["SwiftUI"])
        добавить("WebKit.WebView.BackForwardNavigationGesturesBehavior.automatic()", "WebView.BackForwardNavigationGesturesBehavior", "{ WebView.BackForwardNavigationGesturesBehavior.automatic } as @Sendable () -> WebView.BackForwardNavigationGesturesBehavior", { WebView.BackForwardNavigationGesturesBehavior.automatic } as @Sendable () -> WebView.BackForwardNavigationGesturesBehavior, зависимости: ["SwiftUI"])
        добавить("WebKit.WebView.BackForwardNavigationGesturesBehavior.disabled()", "WebView.BackForwardNavigationGesturesBehavior", "{ WebView.BackForwardNavigationGesturesBehavior.disabled } as @Sendable () -> WebView.BackForwardNavigationGesturesBehavior", { WebView.BackForwardNavigationGesturesBehavior.disabled } as @Sendable () -> WebView.BackForwardNavigationGesturesBehavior, зависимости: ["SwiftUI"])
        добавить("WebKit.WebView.BackForwardNavigationGesturesBehavior.enabled()", "WebView.BackForwardNavigationGesturesBehavior", "{ WebView.BackForwardNavigationGesturesBehavior.enabled } as @Sendable () -> WebView.BackForwardNavigationGesturesBehavior", { WebView.BackForwardNavigationGesturesBehavior.enabled } as @Sendable () -> WebView.BackForwardNavigationGesturesBehavior, зависимости: ["SwiftUI"])
        добавить("WebKit.WebView.ElementFullscreenBehavior.automatic()", "WebView.ElementFullscreenBehavior", "{ WebView.ElementFullscreenBehavior.automatic } as @Sendable () -> WebView.ElementFullscreenBehavior", { WebView.ElementFullscreenBehavior.automatic } as @Sendable () -> WebView.ElementFullscreenBehavior, зависимости: ["SwiftUI"])
        добавить("WebKit.WebView.ElementFullscreenBehavior.disabled()", "WebView.ElementFullscreenBehavior", "{ WebView.ElementFullscreenBehavior.disabled } as @Sendable () -> WebView.ElementFullscreenBehavior", { WebView.ElementFullscreenBehavior.disabled } as @Sendable () -> WebView.ElementFullscreenBehavior, зависимости: ["SwiftUI"])
        добавить("WebKit.WebView.ElementFullscreenBehavior.enabled()", "WebView.ElementFullscreenBehavior", "{ WebView.ElementFullscreenBehavior.enabled } as @Sendable () -> WebView.ElementFullscreenBehavior", { WebView.ElementFullscreenBehavior.enabled } as @Sendable () -> WebView.ElementFullscreenBehavior, зависимости: ["SwiftUI"])
        добавить("WebKit.WebView.LinkPreviewBehavior.automatic()", "WebView.LinkPreviewBehavior", "{ WebView.LinkPreviewBehavior.automatic } as @Sendable () -> WebView.LinkPreviewBehavior", { WebView.LinkPreviewBehavior.automatic } as @Sendable () -> WebView.LinkPreviewBehavior, зависимости: ["SwiftUI"])
        добавить("WebKit.WebView.LinkPreviewBehavior.disabled()", "WebView.LinkPreviewBehavior", "{ WebView.LinkPreviewBehavior.disabled } as @Sendable () -> WebView.LinkPreviewBehavior", { WebView.LinkPreviewBehavior.disabled } as @Sendable () -> WebView.LinkPreviewBehavior, зависимости: ["SwiftUI"])
        добавить("WebKit.WebView.LinkPreviewBehavior.enabled()", "WebView.LinkPreviewBehavior", "{ WebView.LinkPreviewBehavior.enabled } as @Sendable () -> WebView.LinkPreviewBehavior", { WebView.LinkPreviewBehavior.enabled } as @Sendable () -> WebView.LinkPreviewBehavior, зависимости: ["SwiftUI"])
        добавить("WebKit.WebView.MagnificationGesturesBehavior.automatic()", "WebView.MagnificationGesturesBehavior", "{ WebView.MagnificationGesturesBehavior.automatic } as @Sendable () -> WebView.MagnificationGesturesBehavior", { WebView.MagnificationGesturesBehavior.automatic } as @Sendable () -> WebView.MagnificationGesturesBehavior, зависимости: ["SwiftUI"])
        добавить("WebKit.WebView.MagnificationGesturesBehavior.disabled()", "WebView.MagnificationGesturesBehavior", "{ WebView.MagnificationGesturesBehavior.disabled } as @Sendable () -> WebView.MagnificationGesturesBehavior", { WebView.MagnificationGesturesBehavior.disabled } as @Sendable () -> WebView.MagnificationGesturesBehavior, зависимости: ["SwiftUI"])
        добавить("WebKit.WebView.MagnificationGesturesBehavior.enabled()", "WebView.MagnificationGesturesBehavior", "{ WebView.MagnificationGesturesBehavior.enabled } as @Sendable () -> WebView.MagnificationGesturesBehavior", { WebView.MagnificationGesturesBehavior.enabled } as @Sendable () -> WebView.MagnificationGesturesBehavior, зависимости: ["SwiftUI"])
        добавить("WebKit.WebView.init(url:Foundation.URL?)", "WebView", "{ WebView(url: $0) } as @MainActor @Sendable (Foundation.URL?) -> WebView", { WebView(url: $0) } as @MainActor @Sendable (Foundation.URL?) -> WebView, зависимости: ["SwiftUI"], главныйАктор: true)
    }
}
#endif
