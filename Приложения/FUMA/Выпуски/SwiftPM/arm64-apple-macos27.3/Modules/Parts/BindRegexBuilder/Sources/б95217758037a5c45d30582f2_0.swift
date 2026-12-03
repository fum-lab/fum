// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import RegexBuilder

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б95217758037a5c45d30582f2_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RegexBuilder.Anchor.endOfLine()", "Anchor", "{ Anchor.endOfLine } as @MainActor @Sendable () -> Anchor", { Anchor.endOfLine } as @MainActor @Sendable () -> Anchor, главныйАктор: true)
        добавить("RegexBuilder.Anchor.endOfSubject()", "Anchor", "{ Anchor.endOfSubject } as @MainActor @Sendable () -> Anchor", { Anchor.endOfSubject } as @MainActor @Sendable () -> Anchor, главныйАктор: true)
        добавить("RegexBuilder.Anchor.endOfSubjectBeforeNewline()", "Anchor", "{ Anchor.endOfSubjectBeforeNewline } as @MainActor @Sendable () -> Anchor", { Anchor.endOfSubjectBeforeNewline } as @MainActor @Sendable () -> Anchor, главныйАктор: true)
        добавить("RegexBuilder.Anchor.firstMatchingPositionInSubject()", "Anchor", "{ Anchor.firstMatchingPositionInSubject } as @MainActor @Sendable () -> Anchor", { Anchor.firstMatchingPositionInSubject } as @MainActor @Sendable () -> Anchor, главныйАктор: true)
        добавить("RegexBuilder.Anchor.inverted(Anchor)", "Anchor", "{ $0.inverted } as @MainActor @Sendable (Anchor) -> Anchor", { $0.inverted } as @MainActor @Sendable (Anchor) -> Anchor, главныйАктор: true)
        добавить("RegexBuilder.Anchor.startOfLine()", "Anchor", "{ Anchor.startOfLine } as @MainActor @Sendable () -> Anchor", { Anchor.startOfLine } as @MainActor @Sendable () -> Anchor, главныйАктор: true)
        добавить("RegexBuilder.Anchor.startOfSubject()", "Anchor", "{ Anchor.startOfSubject } as @MainActor @Sendable () -> Anchor", { Anchor.startOfSubject } as @MainActor @Sendable () -> Anchor, главныйАктор: true)
        добавить("RegexBuilder.Anchor.textSegmentBoundary()", "Anchor", "{ Anchor.textSegmentBoundary } as @MainActor @Sendable () -> Anchor", { Anchor.textSegmentBoundary } as @MainActor @Sendable () -> Anchor, главныйАктор: true)
        добавить("RegexBuilder.Anchor.wordBoundary()", "Anchor", "{ Anchor.wordBoundary } as @MainActor @Sendable () -> Anchor", { Anchor.wordBoundary } as @MainActor @Sendable () -> Anchor, главныйАктор: true)
        добавить("RegexBuilder.CharacterClass.any()", "CharacterClass", "{ CharacterClass.any } as @MainActor @Sendable () -> CharacterClass", { CharacterClass.any } as @MainActor @Sendable () -> CharacterClass, главныйАктор: true)
        добавить("RegexBuilder.CharacterClass.anyGraphemeCluster()", "CharacterClass", "{ CharacterClass.anyGraphemeCluster } as @MainActor @Sendable () -> CharacterClass", { CharacterClass.anyGraphemeCluster } as @MainActor @Sendable () -> CharacterClass, главныйАктор: true)
        добавить("RegexBuilder.CharacterClass.anyNonNewline()", "CharacterClass", "{ CharacterClass.anyNonNewline } as @MainActor @Sendable () -> CharacterClass", { CharacterClass.anyNonNewline } as @MainActor @Sendable () -> CharacterClass, главныйАктор: true)
        добавить("RegexBuilder.CharacterClass.digit()", "CharacterClass", "{ CharacterClass.digit } as @MainActor @Sendable () -> CharacterClass", { CharacterClass.digit } as @MainActor @Sendable () -> CharacterClass, главныйАктор: true)
        добавить("RegexBuilder.CharacterClass.hexDigit()", "CharacterClass", "{ CharacterClass.hexDigit } as @MainActor @Sendable () -> CharacterClass", { CharacterClass.hexDigit } as @MainActor @Sendable () -> CharacterClass, главныйАктор: true)
        добавить("RegexBuilder.CharacterClass.horizontalWhitespace()", "CharacterClass", "{ CharacterClass.horizontalWhitespace } as @MainActor @Sendable () -> CharacterClass", { CharacterClass.horizontalWhitespace } as @MainActor @Sendable () -> CharacterClass, главныйАктор: true)
        добавить("RegexBuilder.CharacterClass.intersection(CharacterClass,CharacterClass)", "CharacterClass", "{ $0.intersection($1) } as @MainActor @Sendable (CharacterClass, CharacterClass) -> CharacterClass", { $0.intersection($1) } as @MainActor @Sendable (CharacterClass, CharacterClass) -> CharacterClass, главныйАктор: true)
        добавить("RegexBuilder.CharacterClass.inverted(CharacterClass)", "CharacterClass", "{ $0.inverted } as @MainActor @Sendable (CharacterClass) -> CharacterClass", { $0.inverted } as @MainActor @Sendable (CharacterClass) -> CharacterClass, главныйАктор: true)
        добавить("RegexBuilder.CharacterClass.newlineSequence()", "CharacterClass", "{ CharacterClass.newlineSequence } as @MainActor @Sendable () -> CharacterClass", { CharacterClass.newlineSequence } as @MainActor @Sendable () -> CharacterClass, главныйАктор: true)
        добавить("RegexBuilder.CharacterClass.subtracting(CharacterClass,CharacterClass)", "CharacterClass", "{ $0.subtracting($1) } as @MainActor @Sendable (CharacterClass, CharacterClass) -> CharacterClass", { $0.subtracting($1) } as @MainActor @Sendable (CharacterClass, CharacterClass) -> CharacterClass, главныйАктор: true)
        добавить("RegexBuilder.CharacterClass.symmetricDifference(CharacterClass,CharacterClass)", "CharacterClass", "{ $0.symmetricDifference($1) } as @MainActor @Sendable (CharacterClass, CharacterClass) -> CharacterClass", { $0.symmetricDifference($1) } as @MainActor @Sendable (CharacterClass, CharacterClass) -> CharacterClass, главныйАктор: true)
        добавить("RegexBuilder.CharacterClass.union(CharacterClass,CharacterClass)", "CharacterClass", "{ $0.union($1) } as @MainActor @Sendable (CharacterClass, CharacterClass) -> CharacterClass", { $0.union($1) } as @MainActor @Sendable (CharacterClass, CharacterClass) -> CharacterClass, главныйАктор: true)
        добавить("RegexBuilder.CharacterClass.verticalWhitespace()", "CharacterClass", "{ CharacterClass.verticalWhitespace } as @MainActor @Sendable () -> CharacterClass", { CharacterClass.verticalWhitespace } as @MainActor @Sendable () -> CharacterClass, главныйАктор: true)
        добавить("RegexBuilder.CharacterClass.whitespace()", "CharacterClass", "{ CharacterClass.whitespace } as @MainActor @Sendable () -> CharacterClass", { CharacterClass.whitespace } as @MainActor @Sendable () -> CharacterClass, главныйАктор: true)
        добавить("RegexBuilder.CharacterClass.word()", "CharacterClass", "{ CharacterClass.word } as @MainActor @Sendable () -> CharacterClass", { CharacterClass.word } as @MainActor @Sendable () -> CharacterClass, главныйАктор: true)
    }
}
#endif
