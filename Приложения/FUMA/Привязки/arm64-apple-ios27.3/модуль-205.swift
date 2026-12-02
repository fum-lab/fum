// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreML
import CreateMLComponents
import Foundation

extension КаталогAPI {
    mutating func модуль205() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateMLComponents.MLModelImageFeatureExtractor.model(MLModelImageFeatureExtractor)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLModelImageFeatureExtractor) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLModelImageFeatureExtractor) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
    }
}
