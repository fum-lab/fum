// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Network
import WiFiAware

extension КаталогAPI {
    mutating func бb15190012e9ef0dfd4055a50() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WiFiAware.WAPublisherListener.configureParameters(WAPublisherListener,Network.NWParameters)", "Void", "{ $0.configureParameters($1) } as @Sendable (WAPublisherListener, Network.NWParameters) -> Void", { $0.configureParameters($1) } as @Sendable (WAPublisherListener, Network.NWParameters) -> Void, зависимости: ["Network"])
        добавить("WiFiAware.WASubscriberBrowser.configureParameters(WASubscriberBrowser,Network.NWParameters?)", "Network.NWParameters", "{ $0.configureParameters($1) } as @Sendable (WASubscriberBrowser, Network.NWParameters?) -> Network.NWParameters", { $0.configureParameters($1) } as @Sendable (WASubscriberBrowser, Network.NWParameters?) -> Network.NWParameters, зависимости: ["Network"])
    }
}
