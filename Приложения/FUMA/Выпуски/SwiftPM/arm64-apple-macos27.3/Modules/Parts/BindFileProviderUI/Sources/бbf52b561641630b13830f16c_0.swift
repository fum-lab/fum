// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import FileProviderUI
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бbf52b561641630b13830f16c_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FileProviderUI.FPUIActionExtensionContext.completeRequest(FPUIActionExtensionContext)", "Void", "{ $0.completeRequest() } as @MainActor @Sendable (FPUIActionExtensionContext) -> Void", { $0.completeRequest() } as @MainActor @Sendable (FPUIActionExtensionContext) -> Void, главныйАктор: true)
        добавить("FileProviderUI.FPUIActionExtensionViewController.extensionContext(FPUIActionExtensionViewController)", "FPUIActionExtensionContext", "{ $0.extensionContext } as @MainActor @Sendable (FPUIActionExtensionViewController) -> FPUIActionExtensionContext", { $0.extensionContext } as @MainActor @Sendable (FPUIActionExtensionViewController) -> FPUIActionExtensionContext, главныйАктор: true)
        добавить("FileProviderUI.FPUIActionIdentifier.!=(FPUIActionIdentifier,FPUIActionIdentifier)", "Bool", "{ $0 != $1 } as @Sendable (FPUIActionIdentifier, FPUIActionIdentifier) -> Bool", { $0 != $1 } as @Sendable (FPUIActionIdentifier, FPUIActionIdentifier) -> Bool)
        добавить("FileProviderUI.FPUIActionIdentifier.hashValue(FPUIActionIdentifier)", "Int", "{ $0.hashValue } as @Sendable (FPUIActionIdentifier) -> Int", { $0.hashValue } as @Sendable (FPUIActionIdentifier) -> Int)
        добавить("FileProviderUI.FPUIActionIdentifier.init(String)", "FPUIActionIdentifier", "{ FPUIActionIdentifier($0) } as @Sendable (String) -> FPUIActionIdentifier", { FPUIActionIdentifier($0) } as @Sendable (String) -> FPUIActionIdentifier)
        добавить("FileProviderUI.FPUIActionIdentifier.init(rawValue:String)", "FPUIActionIdentifier", "{ FPUIActionIdentifier(rawValue: $0) } as @Sendable (String) -> FPUIActionIdentifier", { FPUIActionIdentifier(rawValue: $0) } as @Sendable (String) -> FPUIActionIdentifier)
        добавить("FileProviderUI.FPUIErrorDomain() get", "String", "{ FileProviderUI.FPUIErrorDomain } as @Sendable () -> String", { FileProviderUI.FPUIErrorDomain } as @Sendable () -> String)
        добавить("FileProviderUI.FPUIExtensionErrorCode.!=(FPUIExtensionErrorCode,FPUIExtensionErrorCode)", "Bool", "{ $0 != $1 } as @Sendable (FPUIExtensionErrorCode, FPUIExtensionErrorCode) -> Bool", { $0 != $1 } as @Sendable (FPUIExtensionErrorCode, FPUIExtensionErrorCode) -> Bool)
        добавить("FileProviderUI.FPUIExtensionErrorCode.failed()", "FPUIExtensionErrorCode", "{ FPUIExtensionErrorCode.failed } as @Sendable () -> FPUIExtensionErrorCode", { FPUIExtensionErrorCode.failed } as @Sendable () -> FPUIExtensionErrorCode)
        добавить("FileProviderUI.FPUIExtensionErrorCode.hashValue(FPUIExtensionErrorCode)", "Int", "{ $0.hashValue } as @Sendable (FPUIExtensionErrorCode) -> Int", { $0.hashValue } as @Sendable (FPUIExtensionErrorCode) -> Int)
        добавить("FileProviderUI.FPUIExtensionErrorCode.init(rawValue:UInt)", "FPUIExtensionErrorCode?", "{ FPUIExtensionErrorCode(rawValue: $0) } as @Sendable (UInt) -> FPUIExtensionErrorCode?", { FPUIExtensionErrorCode(rawValue: $0) } as @Sendable (UInt) -> FPUIExtensionErrorCode?)
        добавить("FileProviderUI.FPUIExtensionErrorCode.userCancelled()", "FPUIExtensionErrorCode", "{ FPUIExtensionErrorCode.userCancelled } as @Sendable () -> FPUIExtensionErrorCode", { FPUIExtensionErrorCode.userCancelled } as @Sendable () -> FPUIExtensionErrorCode)
    }
}
#endif
