// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import Network

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б12a1f09a33600025afa18bff_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Network.kNWErrorDomainDNS() get", "CoreFoundation.CFString", "{ Network.kNWErrorDomainDNS } as @MainActor @Sendable () -> CoreFoundation.CFString", { Network.kNWErrorDomainDNS } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("Network.kNWErrorDomainPOSIX() get", "CoreFoundation.CFString", "{ Network.kNWErrorDomainPOSIX } as @MainActor @Sendable () -> CoreFoundation.CFString", { Network.kNWErrorDomainPOSIX } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("Network.kNWErrorDomainTLS() get", "CoreFoundation.CFString", "{ Network.kNWErrorDomainTLS } as @MainActor @Sendable () -> CoreFoundation.CFString", { Network.kNWErrorDomainTLS } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("Network.kNWErrorDomainWiFiAware() get", "CoreFoundation.CFString", "{ Network.kNWErrorDomainWiFiAware } as @MainActor @Sendable () -> CoreFoundation.CFString", { Network.kNWErrorDomainWiFiAware } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
