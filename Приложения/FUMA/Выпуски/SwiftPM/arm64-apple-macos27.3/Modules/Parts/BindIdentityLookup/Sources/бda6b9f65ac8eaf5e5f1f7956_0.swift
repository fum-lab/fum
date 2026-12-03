// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import IdentityLookup

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бda6b9f65ac8eaf5e5f1f7956_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IdentityLookup.CallLookupExtensionStatus.!=(CallLookupExtensionStatus,CallLookupExtensionStatus)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (CallLookupExtensionStatus, CallLookupExtensionStatus) -> Bool", { $0 != $1 } as @MainActor @Sendable (CallLookupExtensionStatus, CallLookupExtensionStatus) -> Bool, главныйАктор: true)
        добавить("IdentityLookup.CallLookupExtensionStatus.==(CallLookupExtensionStatus,CallLookupExtensionStatus)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (CallLookupExtensionStatus, CallLookupExtensionStatus) -> Bool", { $0 == $1 } as @MainActor @Sendable (CallLookupExtensionStatus, CallLookupExtensionStatus) -> Bool, главныйАктор: true)
        добавить("IdentityLookup.CallLookupExtensionStatus.disabled()", "CallLookupExtensionStatus", "{ CallLookupExtensionStatus.disabled } as @MainActor @Sendable () -> CallLookupExtensionStatus", { CallLookupExtensionStatus.disabled } as @MainActor @Sendable () -> CallLookupExtensionStatus, главныйАктор: true)
        добавить("IdentityLookup.CallLookupExtensionStatus.enabled()", "CallLookupExtensionStatus", "{ CallLookupExtensionStatus.enabled } as @MainActor @Sendable () -> CallLookupExtensionStatus", { CallLookupExtensionStatus.enabled } as @MainActor @Sendable () -> CallLookupExtensionStatus, главныйАктор: true)
        добавить("IdentityLookup.CallLookupExtensionStatus.hashValue(CallLookupExtensionStatus)", "Int", "{ $0.hashValue } as @MainActor @Sendable (CallLookupExtensionStatus) -> Int", { $0.hashValue } as @MainActor @Sendable (CallLookupExtensionStatus) -> Int, главныйАктор: true)
        добавить("IdentityLookup.LiveCallerIDLookupExtensionContext.!=(LiveCallerIDLookupExtensionContext,LiveCallerIDLookupExtensionContext)", "Bool", "{ $0 != $1 } as @Sendable (LiveCallerIDLookupExtensionContext, LiveCallerIDLookupExtensionContext) -> Bool", { $0 != $1 } as @Sendable (LiveCallerIDLookupExtensionContext, LiveCallerIDLookupExtensionContext) -> Bool)
        добавить("IdentityLookup.LiveCallerIDLookupExtensionContext.==(LiveCallerIDLookupExtensionContext,LiveCallerIDLookupExtensionContext)", "Bool", "{ $0 == $1 } as @Sendable (LiveCallerIDLookupExtensionContext, LiveCallerIDLookupExtensionContext) -> Bool", { $0 == $1 } as @Sendable (LiveCallerIDLookupExtensionContext, LiveCallerIDLookupExtensionContext) -> Bool)
        добавить("IdentityLookup.LiveCallerIDLookupExtensionContext.hashValue(LiveCallerIDLookupExtensionContext)", "Int", "{ $0.hashValue } as @Sendable (LiveCallerIDLookupExtensionContext) -> Int", { $0.hashValue } as @Sendable (LiveCallerIDLookupExtensionContext) -> Int)
        добавить("IdentityLookup.LiveCallerIDLookupExtensionContext.init(serviceURL:Foundation.URL,tokenIssuerURL:Foundation.URL,userTierToken:Foundation.Data)", "LiveCallerIDLookupExtensionContext", "{ LiveCallerIDLookupExtensionContext(serviceURL: $0, tokenIssuerURL: $1, userTierToken: $2) } as @Sendable (Foundation.URL, Foundation.URL, Foundation.Data) -> LiveCallerIDLookupExtensionContext", { LiveCallerIDLookupExtensionContext(serviceURL: $0, tokenIssuerURL: $1, userTierToken: $2) } as @Sendable (Foundation.URL, Foundation.URL, Foundation.Data) -> LiveCallerIDLookupExtensionContext)
        добавить("IdentityLookup.LiveCallerIDLookupExtensionContext.userTierToken(LiveCallerIDLookupExtensionContext)", "Foundation.Data", "{ $0.userTierToken } as @Sendable (LiveCallerIDLookupExtensionContext) -> Foundation.Data", { $0.userTierToken } as @Sendable (LiveCallerIDLookupExtensionContext) -> Foundation.Data)
        добавить("IdentityLookup.LiveCallerIDLookupManager.shared()", "LiveCallerIDLookupManager", "{ LiveCallerIDLookupManager.shared } as @MainActor @Sendable () -> LiveCallerIDLookupManager", { LiveCallerIDLookupManager.shared } as @MainActor @Sendable () -> LiveCallerIDLookupManager, главныйАктор: true)
        добавить("IdentityLookup.LiveCallerIDLookupManager.status(LiveCallerIDLookupManager,String)", "CallLookupExtensionStatus", "{ $0.status(forExtensionWithIdentifier: $1) } as @MainActor @Sendable (LiveCallerIDLookupManager, String) -> CallLookupExtensionStatus", { $0.status(forExtensionWithIdentifier: $1) } as @MainActor @Sendable (LiveCallerIDLookupManager, String) -> CallLookupExtensionStatus, главныйАктор: true)
        добавить("IdentityLookup.extensionPointName() get", "String", "{ IdentityLookup.extensionPointName } as @Sendable () -> String", { IdentityLookup.extensionPointName } as @Sendable () -> String)
    }
}
#endif
