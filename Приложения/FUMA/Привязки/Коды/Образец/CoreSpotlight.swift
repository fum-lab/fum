// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreSpotlight
import Foundation

@MainActor func примерCoreSpotlight(_ числа: inout [String: String]) {
    числа["CoreSpotlight.CSIndexError.Code.init(rawValue:Int)"] = String(CSIndexError.Code.indexUnavailableError.rawValue as Int)
    числа["CoreSpotlight.CSSearchQueryContext.SourceOptions.init(rawValue:UInt)"] = String(CSSearchQueryContext.SourceOptions.allowMail.rawValue as UInt)
    числа["CoreSpotlight.CSSearchQueryError.Code.init(rawValue:Int)"] = String(CSSearchQueryError.Code.cancelled.rawValue as Int)
    числа["CoreSpotlight.CSSearchableItem.UpdateListenerOptions.init(rawValue:UInt)"] = String(CSSearchableItem.UpdateListenerOptions.priority.rawValue as UInt)
    числа["CoreSpotlight.CSSuggestion.SuggestionKind.init(rawValue:Int)"] = String(CSSuggestion.SuggestionKind.custom.rawValue as Int)
    числа["CoreSpotlight.CSUserQuery.UserInteractionKind.init(rawValue:Int)"] = String(CSUserQuery.UserInteractionKind.default.rawValue as Int)
}
