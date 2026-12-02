// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CFNetwork
import CoreFoundation
import Foundation

extension КаталогAPI {
    mutating func бb34b4a8e6417f71897031946() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CFNetwork.kCFStreamPropertySSLPeerCertificates() get", "CoreFoundation.CFString", "{ CFNetwork.kCFStreamPropertySSLPeerCertificates } as @MainActor @Sendable () -> CoreFoundation.CFString", { CFNetwork.kCFStreamPropertySSLPeerCertificates } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CFNetwork.kCFStreamSSLAllowsAnyRoot() get", "CoreFoundation.CFString", "{ CFNetwork.kCFStreamSSLAllowsAnyRoot } as @MainActor @Sendable () -> CoreFoundation.CFString", { CFNetwork.kCFStreamSSLAllowsAnyRoot } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CFNetwork.kCFStreamSSLAllowsExpiredCertificates() get", "CoreFoundation.CFString", "{ CFNetwork.kCFStreamSSLAllowsExpiredCertificates } as @MainActor @Sendable () -> CoreFoundation.CFString", { CFNetwork.kCFStreamSSLAllowsExpiredCertificates } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("CFNetwork.kCFStreamSSLAllowsExpiredRoots() get", "CoreFoundation.CFString", "{ CFNetwork.kCFStreamSSLAllowsExpiredRoots } as @MainActor @Sendable () -> CoreFoundation.CFString", { CFNetwork.kCFStreamSSLAllowsExpiredRoots } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
