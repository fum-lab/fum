// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import SystemExtensions

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыSystemExtensions() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("SystemExtensions.OSSystemExtensionError.Code.rawValue(OSSystemExtensionError.Code)", "Int", "{ $0.rawValue } as @Sendable (OSSystemExtensionError.Code) -> Int", { $0.rawValue } as @Sendable (OSSystemExtensionError.Code) -> Int)
        добавить("SystemExtensions.OSSystemExtensionRequest.ReplacementAction.rawValue(OSSystemExtensionRequest.ReplacementAction)", "Int", "{ $0.rawValue } as @Sendable (OSSystemExtensionRequest.ReplacementAction) -> Int", { $0.rawValue } as @Sendable (OSSystemExtensionRequest.ReplacementAction) -> Int)
        добавить("SystemExtensions.OSSystemExtensionRequest.Result.rawValue(OSSystemExtensionRequest.Result)", "Int", "{ $0.rawValue } as @Sendable (OSSystemExtensionRequest.Result) -> Int", { $0.rawValue } as @Sendable (OSSystemExtensionRequest.Result) -> Int)
    }
}
#endif
