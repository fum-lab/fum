// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreML
import CreateML
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бc248589ffcf7744545a52284_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateML.MLHandActionClassifier.model(MLHandActionClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLHandActionClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLHandActionClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLHandPoseClassifier.model(MLHandPoseClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLHandPoseClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLHandPoseClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLImageClassifier.model(MLImageClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLImageClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLImageClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLSoundClassifier.model(MLSoundClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLSoundClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLSoundClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLTextClassifier.model(MLTextClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLTextClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLTextClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
    }
}
#endif
