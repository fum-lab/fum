// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import SystemConfiguration

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa652e8206ffe94760c3a3c0a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SystemConfiguration.SCCopyLastError()", "CoreFoundation.CFError", "SystemConfiguration.SCCopyLastError as @Sendable () -> CoreFoundation.CFError", SystemConfiguration.SCCopyLastError as @Sendable () -> CoreFoundation.CFError, зависимости: ["CoreFoundation"])
        добавить("SystemConfiguration.SCDynamicStoreContext.version(SCDynamicStoreContext)", "CoreFoundation.CFIndex", "{ $0.version } as @MainActor @Sendable (SCDynamicStoreContext) -> CoreFoundation.CFIndex", { $0.version } as @MainActor @Sendable (SCDynamicStoreContext) -> CoreFoundation.CFIndex, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("SystemConfiguration.SCNetworkConnectionContext.version(SCNetworkConnectionContext)", "CoreFoundation.CFIndex", "{ $0.version } as @MainActor @Sendable (SCNetworkConnectionContext) -> CoreFoundation.CFIndex", { $0.version } as @MainActor @Sendable (SCNetworkConnectionContext) -> CoreFoundation.CFIndex, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("SystemConfiguration.SCNetworkReachabilityContext.version(SCNetworkReachabilityContext)", "CoreFoundation.CFIndex", "{ $0.version } as @MainActor @Sendable (SCNetworkReachabilityContext) -> CoreFoundation.CFIndex", { $0.version } as @MainActor @Sendable (SCNetworkReachabilityContext) -> CoreFoundation.CFIndex, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("SystemConfiguration.SCPreferencesContext.version(SCPreferencesContext)", "CoreFoundation.CFIndex", "{ $0.version } as @MainActor @Sendable (SCPreferencesContext) -> CoreFoundation.CFIndex", { $0.version } as @MainActor @Sendable (SCPreferencesContext) -> CoreFoundation.CFIndex, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("SystemConfiguration.kCFErrorDomainSystemConfiguration() get", "CoreFoundation.CFString", "{ SystemConfiguration.kCFErrorDomainSystemConfiguration } as @MainActor @Sendable () -> CoreFoundation.CFString", { SystemConfiguration.kCFErrorDomainSystemConfiguration } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
