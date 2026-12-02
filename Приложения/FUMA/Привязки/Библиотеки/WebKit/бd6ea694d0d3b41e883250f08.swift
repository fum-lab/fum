// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Network
import WebKit

extension КаталогAPI {
    mutating func бd6ea694d0d3b41e883250f08() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WebKit.WKWebsiteDataStore.proxyConfigurations(WKWebsiteDataStore)", "[Network.ProxyConfiguration]", "{ $0.proxyConfigurations } as @MainActor @Sendable (WKWebsiteDataStore) -> [Network.ProxyConfiguration]", { $0.proxyConfigurations } as @MainActor @Sendable (WKWebsiteDataStore) -> [Network.ProxyConfiguration], зависимости: ["Network"], главныйАктор: true)
        добавитьИзменение("WebKit.WKWebsiteDataStore.proxyConfigurations(WKWebsiteDataStore,[Network.ProxyConfiguration]) set", "Void", "{ $0.proxyConfigurations = $1 } as @MainActor @Sendable (inout WKWebsiteDataStore, [Network.ProxyConfiguration]) -> Void", { $0.proxyConfigurations = $1 } as @MainActor @Sendable (inout WKWebsiteDataStore, [Network.ProxyConfiguration]) -> Void, зависимости: ["Network"], главныйАктор: true)
    }
}
