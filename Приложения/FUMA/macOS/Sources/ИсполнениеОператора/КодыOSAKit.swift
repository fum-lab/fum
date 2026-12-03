// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import OSAKit

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыOSAKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("OSAKit.OSALanguageFeatures.rawValue(OSALanguageFeatures)", "UInt", "{ $0.rawValue } as @Sendable (OSALanguageFeatures) -> UInt", { $0.rawValue } as @Sendable (OSALanguageFeatures) -> UInt)
        добавить("OSAKit.OSAScriptState.rawValue(OSAScriptState)", "Int", "{ $0.rawValue } as @Sendable (OSAScriptState) -> Int", { $0.rawValue } as @Sendable (OSAScriptState) -> Int)
        добавить("OSAKit.OSAStorageOptions.rawValue(OSAStorageOptions)", "UInt", "{ $0.rawValue } as @Sendable (OSAStorageOptions) -> UInt", { $0.rawValue } as @Sendable (OSAStorageOptions) -> UInt)
    }
}
#endif
