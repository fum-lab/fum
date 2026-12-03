// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import NaturalLanguage

@MainActor func примерNaturalLanguage(_ числа: inout [String: String]) {
    числа["NaturalLanguage.NLContextualEmbedding.AssetsResult.init(rawValue:Int)"] = String(NLContextualEmbedding.AssetsResult.available.rawValue as Int)
    числа["NaturalLanguage.NLDistanceType.init(rawValue:Int)"] = String(NLDistanceType.cosine.rawValue as Int)
    числа["NaturalLanguage.NLModel.ModelType.init(rawValue:Int)"] = String(NLModel.ModelType.classifier.rawValue as Int)
    числа["NaturalLanguage.NLTagger.AssetsResult.init(rawValue:Int)"] = String(NLTagger.AssetsResult.available.rawValue as Int)
    числа["NaturalLanguage.NLTagger.Options.init(rawValue:UInt)"] = String(NLTagger.Options.joinContractions.rawValue as UInt)
    числа["NaturalLanguage.NLTokenUnit.init(rawValue:Int)"] = String(NLTokenUnit.document.rawValue as Int)
    числа["NaturalLanguage.NLTokenizer.Attributes.init(rawValue:UInt)"] = String(NLTokenizer.Attributes.emoji.rawValue as UInt)
}
