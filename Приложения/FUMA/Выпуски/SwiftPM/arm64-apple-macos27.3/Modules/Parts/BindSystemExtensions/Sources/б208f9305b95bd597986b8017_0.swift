// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SystemExtensions

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б208f9305b95bd597986b8017_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SystemExtensions.OSRelatedKernelExtensionKey() get", "String", "{ SystemExtensions.OSRelatedKernelExtensionKey } as @Sendable () -> String", { SystemExtensions.OSRelatedKernelExtensionKey } as @Sendable () -> String)
        добавить("SystemExtensions.OSSystemExtensionInfo.bundleIdentifier(OSSystemExtensionInfo)", "String", "{ $0.bundleIdentifier } as @Sendable (OSSystemExtensionInfo) -> String", { $0.bundleIdentifier } as @Sendable (OSSystemExtensionInfo) -> String)
        добавить("SystemExtensions.OSSystemExtensionInfo.bundleShortVersion(OSSystemExtensionInfo)", "String", "{ $0.bundleShortVersion } as @Sendable (OSSystemExtensionInfo) -> String", { $0.bundleShortVersion } as @Sendable (OSSystemExtensionInfo) -> String)
        добавить("SystemExtensions.OSSystemExtensionInfo.bundleVersion(OSSystemExtensionInfo)", "String", "{ $0.bundleVersion } as @Sendable (OSSystemExtensionInfo) -> String", { $0.bundleVersion } as @Sendable (OSSystemExtensionInfo) -> String)
        добавить("SystemExtensions.OSSystemExtensionManager.shared()", "OSSystemExtensionManager", "{ OSSystemExtensionManager.shared } as @MainActor @Sendable () -> OSSystemExtensionManager", { OSSystemExtensionManager.shared } as @MainActor @Sendable () -> OSSystemExtensionManager, главныйАктор: true)
        добавить("SystemExtensions.OSSystemExtensionManager.submitRequest(OSSystemExtensionManager,OSSystemExtensionRequest)", "Void", "{ $0.submitRequest($1) } as @MainActor @Sendable (OSSystemExtensionManager, OSSystemExtensionRequest) -> Void", { $0.submitRequest($1) } as @MainActor @Sendable (OSSystemExtensionManager, OSSystemExtensionRequest) -> Void, главныйАктор: true)
        добавить("SystemExtensions.OSSystemExtensionProperties.isAwaitingUserApproval(OSSystemExtensionProperties)", "Bool", "{ $0.isAwaitingUserApproval } as @MainActor @Sendable (OSSystemExtensionProperties) -> Bool", { $0.isAwaitingUserApproval } as @MainActor @Sendable (OSSystemExtensionProperties) -> Bool, главныйАктор: true)
        добавить("SystemExtensions.OSSystemExtensionProperties.isUninstalling(OSSystemExtensionProperties)", "Bool", "{ $0.isUninstalling } as @MainActor @Sendable (OSSystemExtensionProperties) -> Bool", { $0.isUninstalling } as @MainActor @Sendable (OSSystemExtensionProperties) -> Bool, главныйАктор: true)
        добавить("SystemExtensions.OSSystemExtensionProperties.url(OSSystemExtensionProperties)", "Foundation.URL", "{ $0.url } as @MainActor @Sendable (OSSystemExtensionProperties) -> Foundation.URL", { $0.url } as @MainActor @Sendable (OSSystemExtensionProperties) -> Foundation.URL, главныйАктор: true)
        добавить("SystemExtensions.OSSystemExtensionRequest.ReplacementAction.!=(OSSystemExtensionRequest.ReplacementAction,OSSystemExtensionRequest.ReplacementAction)", "Bool", "{ $0 != $1 } as @Sendable (OSSystemExtensionRequest.ReplacementAction, OSSystemExtensionRequest.ReplacementAction) -> Bool", { $0 != $1 } as @Sendable (OSSystemExtensionRequest.ReplacementAction, OSSystemExtensionRequest.ReplacementAction) -> Bool)
        добавить("SystemExtensions.OSSystemExtensionRequest.ReplacementAction.cancel()", "OSSystemExtensionRequest.ReplacementAction", "{ OSSystemExtensionRequest.ReplacementAction.cancel } as @Sendable () -> OSSystemExtensionRequest.ReplacementAction", { OSSystemExtensionRequest.ReplacementAction.cancel } as @Sendable () -> OSSystemExtensionRequest.ReplacementAction)
        добавить("SystemExtensions.OSSystemExtensionRequest.ReplacementAction.hashValue(OSSystemExtensionRequest.ReplacementAction)", "Int", "{ $0.hashValue } as @Sendable (OSSystemExtensionRequest.ReplacementAction) -> Int", { $0.hashValue } as @Sendable (OSSystemExtensionRequest.ReplacementAction) -> Int)
        добавить("SystemExtensions.OSSystemExtensionRequest.ReplacementAction.init(rawValue:Int)", "OSSystemExtensionRequest.ReplacementAction?", "{ OSSystemExtensionRequest.ReplacementAction(rawValue: $0) } as @Sendable (Int) -> OSSystemExtensionRequest.ReplacementAction?", { OSSystemExtensionRequest.ReplacementAction(rawValue: $0) } as @Sendable (Int) -> OSSystemExtensionRequest.ReplacementAction?)
        добавить("SystemExtensions.OSSystemExtensionRequest.ReplacementAction.replace()", "OSSystemExtensionRequest.ReplacementAction", "{ OSSystemExtensionRequest.ReplacementAction.replace } as @Sendable () -> OSSystemExtensionRequest.ReplacementAction", { OSSystemExtensionRequest.ReplacementAction.replace } as @Sendable () -> OSSystemExtensionRequest.ReplacementAction)
        добавить("SystemExtensions.OSSystemExtensionRequest.Result.!=(OSSystemExtensionRequest.Result,OSSystemExtensionRequest.Result)", "Bool", "{ $0 != $1 } as @Sendable (OSSystemExtensionRequest.Result, OSSystemExtensionRequest.Result) -> Bool", { $0 != $1 } as @Sendable (OSSystemExtensionRequest.Result, OSSystemExtensionRequest.Result) -> Bool)
        добавить("SystemExtensions.OSSystemExtensionRequest.Result.completed()", "OSSystemExtensionRequest.Result", "{ OSSystemExtensionRequest.Result.completed } as @Sendable () -> OSSystemExtensionRequest.Result", { OSSystemExtensionRequest.Result.completed } as @Sendable () -> OSSystemExtensionRequest.Result)
        добавить("SystemExtensions.OSSystemExtensionRequest.Result.hashValue(OSSystemExtensionRequest.Result)", "Int", "{ $0.hashValue } as @Sendable (OSSystemExtensionRequest.Result) -> Int", { $0.hashValue } as @Sendable (OSSystemExtensionRequest.Result) -> Int)
        добавить("SystemExtensions.OSSystemExtensionRequest.Result.init(rawValue:Int)", "OSSystemExtensionRequest.Result?", "{ OSSystemExtensionRequest.Result(rawValue: $0) } as @Sendable (Int) -> OSSystemExtensionRequest.Result?", { OSSystemExtensionRequest.Result(rawValue: $0) } as @Sendable (Int) -> OSSystemExtensionRequest.Result?)
        добавить("SystemExtensions.OSSystemExtensionRequest.Result.willCompleteAfterReboot()", "OSSystemExtensionRequest.Result", "{ OSSystemExtensionRequest.Result.willCompleteAfterReboot } as @Sendable () -> OSSystemExtensionRequest.Result", { OSSystemExtensionRequest.Result.willCompleteAfterReboot } as @Sendable () -> OSSystemExtensionRequest.Result)
        добавить("SystemExtensions.OSSystemExtensionRequest.identifier(OSSystemExtensionRequest)", "String", "{ $0.identifier } as @MainActor @Sendable (OSSystemExtensionRequest) -> String", { $0.identifier } as @MainActor @Sendable (OSSystemExtensionRequest) -> String, главныйАктор: true)
    }
}
#endif
