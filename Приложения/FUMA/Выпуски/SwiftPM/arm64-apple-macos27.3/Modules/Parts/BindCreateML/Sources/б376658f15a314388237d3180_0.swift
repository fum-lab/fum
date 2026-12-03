// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreML
import CreateML
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б376658f15a314388237d3180_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateML.MLActionClassifier.model(MLActionClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLActionClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLActionClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLActivityClassifier.model(MLActivityClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLActivityClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLActivityClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLClassifier.model(MLClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLGazetteer.model(MLGazetteer)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLGazetteer) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLGazetteer) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLObjectDetector.model(MLObjectDetector)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLObjectDetector) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLObjectDetector) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLRecommender.model(MLRecommender)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLRecommender) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLRecommender) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLRegressor.model(MLRegressor)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLRegressor) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLRegressor) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLWordEmbedding.model(MLWordEmbedding)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLWordEmbedding) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLWordEmbedding) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLWordTagger.model(MLWordTagger)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLWordTagger) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLWordTagger) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
    }
}
#endif
