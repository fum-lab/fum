// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Symbols
import UIKit

extension КаталогAPI {
    mutating func б65fa62bbfab515fc2a833a7c() {
        часть0()
    }

    private mutating func часть0() {
        добавить("UIKit.UIBarButtonItem.removeAllSymbolEffects(UIBarButtonItem,Symbols.SymbolEffectOptions,Bool)", "Void", "{ $0.removeAllSymbolEffects(options: $1, animated: $2) } as @MainActor @Sendable (UIBarButtonItem, Symbols.SymbolEffectOptions, Bool) -> Void", { $0.removeAllSymbolEffects(options: $1, animated: $2) } as @MainActor @Sendable (UIBarButtonItem, Symbols.SymbolEffectOptions, Bool) -> Void, зависимости: ["Symbols"], главныйАктор: true)
        добавить("UIKit.UIImageView.removeAllSymbolEffects(UIImageView,Symbols.SymbolEffectOptions,Bool)", "Void", "{ $0.removeAllSymbolEffects(options: $1, animated: $2) } as @MainActor @Sendable (UIImageView, Symbols.SymbolEffectOptions, Bool) -> Void", { $0.removeAllSymbolEffects(options: $1, animated: $2) } as @MainActor @Sendable (UIImageView, Symbols.SymbolEffectOptions, Bool) -> Void, зависимости: ["Symbols"], главныйАктор: true)
        добавить("UIKit.UISymbolContentTransition.options(UISymbolContentTransition)", "Symbols.SymbolEffectOptions", "{ $0.options } as @Sendable (UISymbolContentTransition) -> Symbols.SymbolEffectOptions", { $0.options } as @Sendable (UISymbolContentTransition) -> Symbols.SymbolEffectOptions, зависимости: ["Symbols"])
    }
}
