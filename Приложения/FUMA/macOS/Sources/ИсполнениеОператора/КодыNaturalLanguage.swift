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
        добавить("NaturalLanguage.NLContextualEmbeddingKey.rawValue(NLContextualEmbeddingKey)", "String", "{ $0.rawValue } as @Sendable (NLContextualEmbeddingKey) -> String", { $0.rawValue } as @Sendable (NLContextualEmbeddingKey) -> String)
        добавить("NaturalLanguage.NLDistanceType.rawValue(NLDistanceType)", "Int", "{ $0.rawValue } as @Sendable (NLDistanceType) -> Int", { $0.rawValue } as @Sendable (NLDistanceType) -> Int)
        добавить("NaturalLanguage.NLLanguage.rawValue(NLLanguage)", "String", "{ $0.rawValue } as @Sendable (NLLanguage) -> String", { $0.rawValue } as @Sendable (NLLanguage) -> String)
        добавить("NaturalLanguage.NLModel.ModelType.rawValue(NLModel.ModelType)", "Int", "{ $0.rawValue } as @Sendable (NLModel.ModelType) -> Int", { $0.rawValue } as @Sendable (NLModel.ModelType) -> Int)
        добавить("NaturalLanguage.NLScript.rawValue(NLScript)", "String", "{ $0.rawValue } as @Sendable (NLScript) -> String", { $0.rawValue } as @Sendable (NLScript) -> String)
        добавить("NaturalLanguage.NLTag.rawValue(NLTag)", "String", "{ $0.rawValue } as @Sendable (NLTag) -> String", { $0.rawValue } as @Sendable (NLTag) -> String)
        добавить("NaturalLanguage.NLTagScheme.rawValue(NLTagScheme)", "String", "{ $0.rawValue } as @Sendable (NLTagScheme) -> String", { $0.rawValue } as @Sendable (NLTagScheme) -> String)
        добавить("NaturalLanguage.NLTagger.AssetsResult.rawValue(NLTagger.AssetsResult)", "Int", "{ $0.rawValue } as @Sendable (NLTagger.AssetsResult) -> Int", { $0.rawValue } as @Sendable (NLTagger.AssetsResult) -> Int)
        добавить("NaturalLanguage.NLTagger.Options.rawValue(NLTagger.Options)", "UInt", "{ $0.rawValue } as @Sendable (NLTagger.Options) -> UInt", { $0.rawValue } as @Sendable (NLTagger.Options) -> UInt)
        добавить("NaturalLanguage.NLTokenUnit.rawValue(NLTokenUnit)", "Int", "{ $0.rawValue } as @Sendable (NLTokenUnit) -> Int", { $0.rawValue } as @Sendable (NLTokenUnit) -> Int)
        добавить("NaturalLanguage.NLTokenizer.Attributes.rawValue(NLTokenizer.Attributes)", "UInt", "{ $0.rawValue } as @Sendable (NLTokenizer.Attributes) -> UInt", { $0.rawValue } as @Sendable (NLTokenizer.Attributes) -> UInt)
    }
}
#endif
