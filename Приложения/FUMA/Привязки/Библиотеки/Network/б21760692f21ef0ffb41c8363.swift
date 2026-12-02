// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Network
import dnssd

extension КаталогAPI {
    mutating func б21760692f21ef0ffb41c8363() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Network.NWError.dns(dnssd.DNSServiceErrorType)", "NWError", "{ NWError.dns($0) } as @Sendable (dnssd.DNSServiceErrorType) -> NWError", { NWError.dns($0) } as @Sendable (dnssd.DNSServiceErrorType) -> NWError, зависимости: ["dnssd"])
    }
}
