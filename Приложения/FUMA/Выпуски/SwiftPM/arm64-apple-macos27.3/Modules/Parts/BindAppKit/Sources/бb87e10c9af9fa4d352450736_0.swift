// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import Symbols

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb87e10c9af9fa4d352450736_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppKit.NSImageView.removeAllSymbolEffects(NSImageView,Symbols.SymbolEffectOptions,Bool)", "Void", "{ $0.removeAllSymbolEffects(options: $1, animated: $2) } as @MainActor @Sendable (NSImageView, Symbols.SymbolEffectOptions, Bool) -> Void", { $0.removeAllSymbolEffects(options: $1, animated: $2) } as @MainActor @Sendable (NSImageView, Symbols.SymbolEffectOptions, Bool) -> Void, зависимости: ["Symbols"], главныйАктор: true)
    }
}
#endif
