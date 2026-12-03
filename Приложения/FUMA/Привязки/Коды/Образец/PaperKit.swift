// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import PaperKit

@MainActor func примерPaperKit(_ значения: inout [String: String]) {
    значения["PaperKit.FeatureSet.ContentVersion.init(rawValue:Int)"] = String(FeatureSet.ContentVersion.latest.rawValue as Int)
    значения["PaperKit.FeatureSet.LineMarkerPositions.init(rawValue:Int)"] = String(FeatureSet.LineMarkerPositions.all.rawValue as Int)
    значения["PaperKit.MarkupAutoresizing.init(rawValue:Int)"] = String(MarkupAutoresizing.flexibleHeight.rawValue as Int)
    значения["PaperKit.MarkupInteractions.init(rawValue:Int)"] = String(MarkupInteractions.all.rawValue as Int)
    значения["PaperKit.PaperMarkupViewController.ScrollConfiguration.Axis.init(rawValue:Int)"] = String(PaperMarkupViewController.ScrollConfiguration.Axis.both.rawValue as Int)
}
