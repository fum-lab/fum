// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1812551abe7b19627b1be14f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Foundation.NSCharacterSet.longCharacterIsMember(NSCharacterSet,Darwin.UTF32Char)", "Bool", "{ $0.longCharacterIsMember($1) } as @MainActor @Sendable (NSCharacterSet, Darwin.UTF32Char) -> Bool", { $0.longCharacterIsMember($1) } as @MainActor @Sendable (NSCharacterSet, Darwin.UTF32Char) -> Bool, зависимости: ["Darwin"], главныйАктор: true)
    }
}
#endif
