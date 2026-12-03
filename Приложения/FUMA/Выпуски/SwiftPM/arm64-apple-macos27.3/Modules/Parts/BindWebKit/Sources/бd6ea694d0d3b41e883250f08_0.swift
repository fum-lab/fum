// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Network
import WebKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd6ea694d0d3b41e883250f08_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WebKit.WKWebsiteDataStore.proxyConfigurations(WKWebsiteDataStore)", "[Network.ProxyConfiguration]", "{ $0.proxyConfigurations } as @MainActor @Sendable (WKWebsiteDataStore) -> [Network.ProxyConfiguration]", { $0.proxyConfigurations } as @MainActor @Sendable (WKWebsiteDataStore) -> [Network.ProxyConfiguration], зависимости: ["Network"], главныйАктор: true)
        добавитьИзменение("WebKit.WKWebsiteDataStore.proxyConfigurations(WKWebsiteDataStore,[Network.ProxyConfiguration]) set", "Void", "{ $0.proxyConfigurations = $1 } as @MainActor @Sendable (inout WKWebsiteDataStore, [Network.ProxyConfiguration]) -> Void", { $0.proxyConfigurations = $1 } as @MainActor @Sendable (inout WKWebsiteDataStore, [Network.ProxyConfiguration]) -> Void, зависимости: ["Network"], главныйАктор: true)
    }
}
#endif
