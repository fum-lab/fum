// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import LinkSecurity

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бdb203591091b215e58431c16_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("LinkSecurity.LSLinkSecurityManager.addFlaggedURL(LSLinkSecurityManager,Foundation.URL)", "Void", "{ $0.addFlaggedURL($1) } as @MainActor @Sendable (LSLinkSecurityManager, Foundation.URL) -> Void", { $0.addFlaggedURL($1) } as @MainActor @Sendable (LSLinkSecurityManager, Foundation.URL) -> Void, главныйАктор: true)
        добавить("LinkSecurity.LSLinkSecurityManager.addFlaggedURLs(LSLinkSecurityManager,[Foundation.URL])", "Void", "{ $0.addFlaggedURLs($1) } as @MainActor @Sendable (LSLinkSecurityManager, [Foundation.URL]) -> Void", { $0.addFlaggedURLs($1) } as @MainActor @Sendable (LSLinkSecurityManager, [Foundation.URL]) -> Void, главныйАктор: true)
        добавить("LinkSecurity.LSLinkSecurityManager.hasFlaggedURLs(LSLinkSecurityManager)", "Bool", "{ $0.hasFlaggedURLs } as @MainActor @Sendable (LSLinkSecurityManager) -> Bool", { $0.hasFlaggedURLs } as @MainActor @Sendable (LSLinkSecurityManager) -> Bool, главныйАктор: true)
        добавитьОжидание("LinkSecurity.LSLinkSecurityManager.isFlaggedURL(LSLinkSecurityManager,Foundation.URL) async", "Bool", "{ await $0.isFlaggedURL($1) } as @MainActor @Sendable (LSLinkSecurityManager, Foundation.URL) async -> Bool", { await $0.isFlaggedURL($1) } as @MainActor @Sendable (LSLinkSecurityManager, Foundation.URL) async -> Bool, главныйАктор: true)
        добавить("LinkSecurity.LSLinkSecurityManager.shared()", "LSLinkSecurityManager", "{ LSLinkSecurityManager.shared } as @MainActor @Sendable () -> LSLinkSecurityManager", { LSLinkSecurityManager.shared } as @MainActor @Sendable () -> LSLinkSecurityManager, главныйАктор: true)
    }
}
#endif
