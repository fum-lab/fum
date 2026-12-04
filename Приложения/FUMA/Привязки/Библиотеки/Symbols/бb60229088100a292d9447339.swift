// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Symbols

extension КаталогAPI {
    mutating func бb60229088100a292d9447339() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Symbols.SymbolEffectOptions.repeat(SymbolEffectOptions,SymbolEffectOptions.RepeatBehavior)", "SymbolEffectOptions", "{ $0.repeat($1) } as @MainActor @Sendable (SymbolEffectOptions, SymbolEffectOptions.RepeatBehavior) -> SymbolEffectOptions", { $0.repeat($1) } as @MainActor @Sendable (SymbolEffectOptions, SymbolEffectOptions.RepeatBehavior) -> SymbolEffectOptions, главныйАктор: true)
        добавить("Symbols.SymbolEffectOptions.repeat(SymbolEffectOptions.RepeatBehavior)", "SymbolEffectOptions", "{ SymbolEffectOptions.repeat($0) } as @MainActor @Sendable (SymbolEffectOptions.RepeatBehavior) -> SymbolEffectOptions", { SymbolEffectOptions.repeat($0) } as @MainActor @Sendable (SymbolEffectOptions.RepeatBehavior) -> SymbolEffectOptions, главныйАктор: true)
    }
}
