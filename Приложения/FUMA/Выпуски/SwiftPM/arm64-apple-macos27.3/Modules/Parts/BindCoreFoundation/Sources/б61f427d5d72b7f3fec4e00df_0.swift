// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б61f427d5d72b7f3fec4e00df_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreFoundation.CFCharacterSetIsCharacterMember(CFCharacterSet,Darwin.UniChar)", "Bool", "CoreFoundation.CFCharacterSetIsCharacterMember as @MainActor @Sendable (CFCharacterSet, Darwin.UniChar) -> Bool", CoreFoundation.CFCharacterSetIsCharacterMember as @MainActor @Sendable (CFCharacterSet, Darwin.UniChar) -> Bool, зависимости: ["Darwin"], главныйАктор: true)
        добавить("CoreFoundation.CFCharacterSetIsLongCharacterMember(CFCharacterSet,Darwin.UTF32Char)", "Bool", "CoreFoundation.CFCharacterSetIsLongCharacterMember as @MainActor @Sendable (CFCharacterSet, Darwin.UTF32Char) -> Bool", CoreFoundation.CFCharacterSetIsLongCharacterMember as @MainActor @Sendable (CFCharacterSet, Darwin.UTF32Char) -> Bool, зависимости: ["Darwin"], главныйАктор: true)
        добавить("CoreFoundation.CFStringGetCharacterAtIndex(CFString,CFIndex)", "Darwin.UniChar", "CoreFoundation.CFStringGetCharacterAtIndex as @MainActor @Sendable (CFString, CFIndex) -> Darwin.UniChar", CoreFoundation.CFStringGetCharacterAtIndex as @MainActor @Sendable (CFString, CFIndex) -> Darwin.UniChar, зависимости: ["Darwin"], главныйАктор: true)
        добавить("CoreFoundation.CFStringGetLongCharacterForSurrogatePair(Darwin.UniChar,Darwin.UniChar)", "Darwin.UTF32Char", "CoreFoundation.CFStringGetLongCharacterForSurrogatePair as @Sendable (Darwin.UniChar, Darwin.UniChar) -> Darwin.UTF32Char", CoreFoundation.CFStringGetLongCharacterForSurrogatePair as @Sendable (Darwin.UniChar, Darwin.UniChar) -> Darwin.UTF32Char, зависимости: ["Darwin"])
        добавить("CoreFoundation.CFStringIsSurrogateHighCharacter(Darwin.UniChar)", "Bool", "CoreFoundation.CFStringIsSurrogateHighCharacter as @Sendable (Darwin.UniChar) -> Bool", CoreFoundation.CFStringIsSurrogateHighCharacter as @Sendable (Darwin.UniChar) -> Bool, зависимости: ["Darwin"])
        добавить("CoreFoundation.CFStringIsSurrogateLowCharacter(Darwin.UniChar)", "Bool", "CoreFoundation.CFStringIsSurrogateLowCharacter as @Sendable (Darwin.UniChar) -> Bool", CoreFoundation.CFStringIsSurrogateLowCharacter as @Sendable (Darwin.UniChar) -> Bool, зависимости: ["Darwin"])
    }
}
#endif
