// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б885fdedeebed7b481f9527fb_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppKit.NSATSTypesetter.hyphenCharacter(NSATSTypesetter,Int)", "Darwin.UTF32Char", "{ $0.hyphenCharacter(forGlyphAt: $1) } as @MainActor @Sendable (NSATSTypesetter, Int) -> Darwin.UTF32Char", { $0.hyphenCharacter(forGlyphAt: $1) } as @MainActor @Sendable (NSATSTypesetter, Int) -> Darwin.UTF32Char, зависимости: ["Darwin"], главныйАктор: true)
        добавить("AppKit.NSTypesetter.hyphenCharacter(NSTypesetter,Int)", "Darwin.UTF32Char", "{ $0.hyphenCharacter(forGlyphAt: $1) } as @MainActor @Sendable (NSTypesetter, Int) -> Darwin.UTF32Char", { $0.hyphenCharacter(forGlyphAt: $1) } as @MainActor @Sendable (NSTypesetter, Int) -> Darwin.UTF32Char, зависимости: ["Darwin"], главныйАктор: true)
    }
}
#endif
