// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SafariServices

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe7b993eaecc1ead8746793b8_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("SafariServices.SFContentBlockerManager.reloadContentBlocker(withIdentifier:String) async throws", "Void", "{ try await SFContentBlockerManager.reloadContentBlocker(withIdentifier: $0) } as @Sendable (String) async throws -> Void", { try await SFContentBlockerManager.reloadContentBlocker(withIdentifier: $0) } as @Sendable (String) async throws -> Void)
        добавитьОжидание("SafariServices.SFContentBlockerManager.stateOfContentBlocker(withIdentifier:String) async throws", "SFContentBlockerState", "{ try await SFContentBlockerManager.stateOfContentBlocker(withIdentifier: $0) } as @MainActor @Sendable (String) async throws -> SFContentBlockerState", { try await SFContentBlockerManager.stateOfContentBlocker(withIdentifier: $0) } as @MainActor @Sendable (String) async throws -> SFContentBlockerState, главныйАктор: true)
        добавить("SafariServices.SFContentBlockerState.isEnabled(SFContentBlockerState)", "Bool", "{ $0.isEnabled } as @MainActor @Sendable (SFContentBlockerState) -> Bool", { $0.isEnabled } as @MainActor @Sendable (SFContentBlockerState) -> Bool, главныйАктор: true)
        добавить("SafariServices.SFErrorDomain() get", "String", "{ SafariServices.SFErrorDomain } as @Sendable () -> String", { SafariServices.SFErrorDomain } as @Sendable () -> String)
        добавить("SafariServices.SFExtensionMessageKey() get", "String", "{ SafariServices.SFExtensionMessageKey } as @Sendable () -> String", { SafariServices.SFExtensionMessageKey } as @Sendable () -> String)
        добавить("SafariServices.SFExtensionProfileKey() get", "String", "{ SafariServices.SFExtensionProfileKey } as @Sendable () -> String", { SafariServices.SFExtensionProfileKey } as @Sendable () -> String)
        добавить("SafariServices.SFSafariExtensionState.isEnabled(SFSafariExtensionState)", "Bool", "{ $0.isEnabled } as @Sendable (SFSafariExtensionState) -> Bool", { $0.isEnabled } as @Sendable (SFSafariExtensionState) -> Bool)
    }
}
#endif
