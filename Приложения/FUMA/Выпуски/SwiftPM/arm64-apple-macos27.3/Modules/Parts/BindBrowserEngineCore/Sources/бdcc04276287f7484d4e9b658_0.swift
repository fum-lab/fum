// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import BrowserEngineCore
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бdcc04276287f7484d4e9b658_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("BrowserEngineCore.BE_JIT_WRITE_PROTECT_TAG() get", "Int", "{ BrowserEngineCore.BE_JIT_WRITE_PROTECT_TAG } as @Sendable () -> Int", { BrowserEngineCore.BE_JIT_WRITE_PROTECT_TAG } as @Sendable () -> Int)
    }
}
#endif
