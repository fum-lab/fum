// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import FileProviderUI
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыFileProviderUI() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("FileProviderUI.FPUIActionIdentifier.rawValue(FPUIActionIdentifier)", "String", "{ $0.rawValue } as @Sendable (FPUIActionIdentifier) -> String", { $0.rawValue } as @Sendable (FPUIActionIdentifier) -> String)
        добавить("FileProviderUI.FPUIExtensionErrorCode.rawValue(FPUIExtensionErrorCode)", "UInt", "{ $0.rawValue } as @Sendable (FPUIExtensionErrorCode) -> UInt", { $0.rawValue } as @Sendable (FPUIExtensionErrorCode) -> UInt)
    }
}
#endif
