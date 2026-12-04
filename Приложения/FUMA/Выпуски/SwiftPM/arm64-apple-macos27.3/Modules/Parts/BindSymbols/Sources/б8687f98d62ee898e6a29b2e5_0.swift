// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import Symbols

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б8687f98d62ee898e6a29b2e5_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Symbols.SymbolEffectOptions.repeat(SymbolEffectOptions,SymbolEffectOptions.RepeatBehavior)", "SymbolEffectOptions", "{ $0.`repeat`($1) } as @MainActor @Sendable (SymbolEffectOptions, SymbolEffectOptions.RepeatBehavior) -> SymbolEffectOptions", { $0.`repeat`($1) } as @MainActor @Sendable (SymbolEffectOptions, SymbolEffectOptions.RepeatBehavior) -> SymbolEffectOptions, главныйАктор: true)
        добавить("Symbols.SymbolEffectOptions.repeat(SymbolEffectOptions.RepeatBehavior)", "SymbolEffectOptions", "{ SymbolEffectOptions.`repeat`($0) } as @MainActor @Sendable (SymbolEffectOptions.RepeatBehavior) -> SymbolEffectOptions", { SymbolEffectOptions.`repeat`($0) } as @MainActor @Sendable (SymbolEffectOptions.RepeatBehavior) -> SymbolEffectOptions, главныйАктор: true)
    }
}
#endif
