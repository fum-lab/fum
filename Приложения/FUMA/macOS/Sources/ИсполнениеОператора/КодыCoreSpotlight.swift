// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreSpotlight
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreSpotlight() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreSpotlight.CSIndexError.Code.rawValue(CSIndexError.Code)", "Int", "{ $0.rawValue } as @Sendable (CSIndexError.Code) -> Int", { $0.rawValue } as @Sendable (CSIndexError.Code) -> Int)
        добавить("CoreSpotlight.CSSearchQueryContext.SourceOptions.rawValue(CSSearchQueryContext.SourceOptions)", "UInt", "{ $0.rawValue } as @Sendable (CSSearchQueryContext.SourceOptions) -> UInt", { $0.rawValue } as @Sendable (CSSearchQueryContext.SourceOptions) -> UInt)
        добавить("CoreSpotlight.CSSearchQueryError.Code.rawValue(CSSearchQueryError.Code)", "Int", "{ $0.rawValue } as @Sendable (CSSearchQueryError.Code) -> Int", { $0.rawValue } as @Sendable (CSSearchQueryError.Code) -> Int)
        добавить("CoreSpotlight.CSSearchableItem.UpdateListenerOptions.rawValue(CSSearchableItem.UpdateListenerOptions)", "UInt", "{ $0.rawValue } as @Sendable (CSSearchableItem.UpdateListenerOptions) -> UInt", { $0.rawValue } as @Sendable (CSSearchableItem.UpdateListenerOptions) -> UInt)
        добавить("CoreSpotlight.CSSuggestion.SuggestionKind.rawValue(CSSuggestion.SuggestionKind)", "Int", "{ $0.rawValue } as @Sendable (CSSuggestion.SuggestionKind) -> Int", { $0.rawValue } as @Sendable (CSSuggestion.SuggestionKind) -> Int)
        добавить("CoreSpotlight.CSUserQuery.UserInteractionKind.rawValue(CSUserQuery.UserInteractionKind)", "Int", "{ $0.rawValue } as @Sendable (CSUserQuery.UserInteractionKind) -> Int", { $0.rawValue } as @Sendable (CSUserQuery.UserInteractionKind) -> Int)
    }
}
#endif
