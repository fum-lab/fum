// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import NaturalLanguage

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыNaturalLanguage() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("NaturalLanguage.NLContextualEmbedding.AssetsResult.rawValue(NLContextualEmbedding.AssetsResult)", "Int", "{ $0.rawValue } as @Sendable (NLContextualEmbedding.AssetsResult) -> Int", { $0.rawValue } as @Sendable (NLContextualEmbedding.AssetsResult) -> Int)
        добавить("NaturalLanguage.NLDistanceType.rawValue(NLDistanceType)", "Int", "{ $0.rawValue } as @Sendable (NLDistanceType) -> Int", { $0.rawValue } as @Sendable (NLDistanceType) -> Int)
        добавить("NaturalLanguage.NLModel.ModelType.rawValue(NLModel.ModelType)", "Int", "{ $0.rawValue } as @Sendable (NLModel.ModelType) -> Int", { $0.rawValue } as @Sendable (NLModel.ModelType) -> Int)
        добавить("NaturalLanguage.NLTagger.AssetsResult.rawValue(NLTagger.AssetsResult)", "Int", "{ $0.rawValue } as @Sendable (NLTagger.AssetsResult) -> Int", { $0.rawValue } as @Sendable (NLTagger.AssetsResult) -> Int)
        добавить("NaturalLanguage.NLTagger.Options.rawValue(NLTagger.Options)", "UInt", "{ $0.rawValue } as @Sendable (NLTagger.Options) -> UInt", { $0.rawValue } as @Sendable (NLTagger.Options) -> UInt)
        добавить("NaturalLanguage.NLTokenUnit.rawValue(NLTokenUnit)", "Int", "{ $0.rawValue } as @Sendable (NLTokenUnit) -> Int", { $0.rawValue } as @Sendable (NLTokenUnit) -> Int)
        добавить("NaturalLanguage.NLTokenizer.Attributes.rawValue(NLTokenizer.Attributes)", "UInt", "{ $0.rawValue } as @Sendable (NLTokenizer.Attributes) -> UInt", { $0.rawValue } as @Sendable (NLTokenizer.Attributes) -> UInt)
    }
}
#endif
