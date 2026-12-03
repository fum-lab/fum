// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreML
import CreateMLComponents
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb13ed8f9beb6481fa065039b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateMLComponents.MLModelImageFeatureExtractor.model(MLModelImageFeatureExtractor)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLModelImageFeatureExtractor) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLModelImageFeatureExtractor) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
    }
}
#endif
