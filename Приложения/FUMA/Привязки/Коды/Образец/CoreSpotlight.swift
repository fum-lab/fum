// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreSpotlight
import Foundation
import FoundationModels

@MainActor func примерCoreSpotlight(_ значения: inout [String: String]) {
    значения["CoreSpotlight.CSIndexError.Code.init(rawValue:Int)"] = String(CSIndexError.Code.indexUnavailableError.rawValue as Int)
    значения["CoreSpotlight.CSSearchQueryContext.SourceOptions.init(rawValue:UInt)"] = String(CSSearchQueryContext.SourceOptions.allowMail.rawValue as UInt)
    значения["CoreSpotlight.CSSearchQueryError.Code.init(rawValue:Int)"] = String(CSSearchQueryError.Code.cancelled.rawValue as Int)
    значения["CoreSpotlight.CSSearchableItem.UpdateListenerOptions.init(rawValue:UInt)"] = String(CSSearchableItem.UpdateListenerOptions.priority.rawValue as UInt)
    значения["CoreSpotlight.CSSuggestion.SuggestionKind.init(rawValue:Int)"] = String(CSSuggestion.SuggestionKind.custom.rawValue as Int)
    значения["CoreSpotlight.CSUserQuery.UserInteractionKind.init(rawValue:Int)"] = String(CSUserQuery.UserInteractionKind.default.rawValue as Int)
    значения["CoreSpotlight.SearchPipelineDataType.init(rawValue:String)"] = String(SearchPipelineDataType.count.rawValue as String)
    значения["CoreSpotlight.SearchableItemAttribute.init(rawValue:String)"] = String(SearchableItemAttribute.accountHandles.rawValue as String)
}
