// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import PaperKit

@MainActor func примерPaperKit(_ числа: inout [String: String]) {
    числа["PaperKit.FeatureSet.ContentVersion.init(rawValue:Int)"] = String(FeatureSet.ContentVersion.latest.rawValue as Int)
    числа["PaperKit.FeatureSet.LineMarkerPositions.init(rawValue:Int)"] = String(FeatureSet.LineMarkerPositions.all.rawValue as Int)
    числа["PaperKit.MarkupAutoresizing.init(rawValue:Int)"] = String(MarkupAutoresizing.flexibleHeight.rawValue as Int)
    числа["PaperKit.MarkupInteractions.init(rawValue:Int)"] = String(MarkupInteractions.all.rawValue as Int)
    числа["PaperKit.PaperMarkupViewController.ScrollConfiguration.Axis.init(rawValue:Int)"] = String(PaperMarkupViewController.ScrollConfiguration.Axis.both.rawValue as Int)
}
