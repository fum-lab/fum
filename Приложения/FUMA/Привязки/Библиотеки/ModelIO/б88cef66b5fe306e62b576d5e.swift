// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import ModelIO

extension КаталогAPI {
    mutating func б88cef66b5fe306e62b576d5e() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ModelIO.MDLTexture.write(MDLTexture,Foundation.URL,CoreFoundation.CFString)", "Bool", "{ $0.write(to: $1, type: $2) } as @MainActor @Sendable (MDLTexture, Foundation.URL, CoreFoundation.CFString) -> Bool", { $0.write(to: $1, type: $2) } as @MainActor @Sendable (MDLTexture, Foundation.URL, CoreFoundation.CFString) -> Bool, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ModelIO.MDLTexture.write(MDLTexture,Foundation.URL,CoreFoundation.CFString,Int)", "Bool", "{ $0.write(to: $1, type: $2, level: $3) } as @MainActor @Sendable (MDLTexture, Foundation.URL, CoreFoundation.CFString, Int) -> Bool", { $0.write(to: $1, type: $2, level: $3) } as @MainActor @Sendable (MDLTexture, Foundation.URL, CoreFoundation.CFString, Int) -> Bool, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
