// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Network
import dnssd

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б21760692f21ef0ffb41c8363_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Network.NWError.dns(dnssd.DNSServiceErrorType)", "NWError", "{ NWError.dns($0) } as @Sendable (dnssd.DNSServiceErrorType) -> NWError", { NWError.dns($0) } as @Sendable (dnssd.DNSServiceErrorType) -> NWError, зависимости: ["dnssd"])
    }
}
#endif
