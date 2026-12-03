// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import ModelIO

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б88cef66b5fe306e62b576d5e_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ModelIO.MDLTexture.write(MDLTexture,Foundation.URL,CoreFoundation.CFString)", "Bool", "{ $0.write(to: $1, type: $2) } as @MainActor @Sendable (MDLTexture, Foundation.URL, CoreFoundation.CFString) -> Bool", { $0.write(to: $1, type: $2) } as @MainActor @Sendable (MDLTexture, Foundation.URL, CoreFoundation.CFString) -> Bool, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("ModelIO.MDLTexture.write(MDLTexture,Foundation.URL,CoreFoundation.CFString,Int)", "Bool", "{ $0.write(to: $1, type: $2, level: $3) } as @MainActor @Sendable (MDLTexture, Foundation.URL, CoreFoundation.CFString, Int) -> Bool", { $0.write(to: $1, type: $2, level: $3) } as @MainActor @Sendable (MDLTexture, Foundation.URL, CoreFoundation.CFString, Int) -> Bool, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
