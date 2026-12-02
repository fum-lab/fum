// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import WebKit

extension КаталогAPI {
    mutating func б8dc535e359d69f37c8fe16e7() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WebKit.WKWebView.isBlockedByScreenTime(WKWebView)", "Bool", "{ $0.isBlockedByScreenTime } as @MainActor @Sendable (WKWebView) -> Bool", { $0.isBlockedByScreenTime } as @MainActor @Sendable (WKWebView) -> Bool, главныйАктор: true)
        добавить("WebKit.WKWebsiteDataTypeScreenTime() get", "String", "{ WebKit.WKWebsiteDataTypeScreenTime } as @Sendable () -> String", { WebKit.WKWebsiteDataTypeScreenTime } as @Sendable () -> String)
        добавить("WebKit.WebPage.Configuration.showsSystemScreenTimeBlockingView(WebPage.Configuration)", "Bool", "{ $0.showsSystemScreenTimeBlockingView } as @MainActor @Sendable (WebPage.Configuration) -> Bool", { $0.showsSystemScreenTimeBlockingView } as @MainActor @Sendable (WebPage.Configuration) -> Bool, главныйАктор: true)
        добавитьИзменение("WebKit.WebPage.Configuration.showsSystemScreenTimeBlockingView(WebPage.Configuration,Bool) set", "Void", "{ $0.showsSystemScreenTimeBlockingView = $1 } as @MainActor @Sendable (inout WebPage.Configuration, Bool) -> Void", { $0.showsSystemScreenTimeBlockingView = $1 } as @MainActor @Sendable (inout WebPage.Configuration, Bool) -> Void, главныйАктор: true)
        добавить("WebKit.WebPage.isBlockedByScreenTime(WebPage)", "Bool", "{ $0.isBlockedByScreenTime } as @MainActor @Sendable (WebPage) -> Bool", { $0.isBlockedByScreenTime } as @MainActor @Sendable (WebPage) -> Bool, главныйАктор: true)
    }
}
