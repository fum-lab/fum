// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreSpotlight
import Foundation

extension КаталогAPI {
    mutating func б00a9cc6053ef3252e9aaabf0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreSpotlight.CSActionIdentifier() get", "String", "{ CoreSpotlight.CSActionIdentifier } as @Sendable () -> String", { CoreSpotlight.CSActionIdentifier } as @Sendable () -> String)
        добавить("CoreSpotlight.CSSearchableIndex.default()", "CSSearchableIndex", "{ CSSearchableIndex.default() } as @MainActor @Sendable () -> CSSearchableIndex", { CSSearchableIndex.default() } as @MainActor @Sendable () -> CSSearchableIndex, главныйАктор: true)
        добавить("CoreSpotlight.CSSearchableItemAttributeSet.actionIdentifiers(CSSearchableItemAttributeSet)", "[String]", "{ $0.actionIdentifiers } as @MainActor @Sendable (CSSearchableItemAttributeSet) -> [String]", { $0.actionIdentifiers } as @MainActor @Sendable (CSSearchableItemAttributeSet) -> [String], главныйАктор: true)
        добавитьИзменение("CoreSpotlight.CSSearchableItemAttributeSet.actionIdentifiers(CSSearchableItemAttributeSet,[String]) set", "Void", "{ $0.actionIdentifiers = $1 } as @MainActor @Sendable (inout CSSearchableItemAttributeSet, [String]) -> Void", { $0.actionIdentifiers = $1 } as @MainActor @Sendable (inout CSSearchableItemAttributeSet, [String]) -> Void, главныйАктор: true)
    }
}
