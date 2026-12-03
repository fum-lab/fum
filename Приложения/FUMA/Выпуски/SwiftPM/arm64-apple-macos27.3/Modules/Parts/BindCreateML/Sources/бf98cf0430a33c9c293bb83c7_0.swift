// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreML
import CreateML
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf98cf0430a33c9c293bb83c7_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateML.MLBoostedTreeClassifier.model(MLBoostedTreeClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLBoostedTreeClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLBoostedTreeClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLBoostedTreeRegressor.model(MLBoostedTreeRegressor)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLBoostedTreeRegressor) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLBoostedTreeRegressor) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLDataValue.MultiArrayType.init(CoreML.MLMultiArray)", "MLDataValue.MultiArrayType", "{ MLDataValue.MultiArrayType($0) } as @MainActor @Sendable (CoreML.MLMultiArray) -> MLDataValue.MultiArrayType", { MLDataValue.MultiArrayType($0) } as @MainActor @Sendable (CoreML.MLMultiArray) -> MLDataValue.MultiArrayType, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLDataValue.MultiArrayType.mlMultiArray(MLDataValue.MultiArrayType)", "CoreML.MLMultiArray", "{ $0.mlMultiArray } as @MainActor @Sendable (MLDataValue.MultiArrayType) -> CoreML.MLMultiArray", { $0.mlMultiArray } as @MainActor @Sendable (MLDataValue.MultiArrayType) -> CoreML.MLMultiArray, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLDecisionTreeClassifier.model(MLDecisionTreeClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLDecisionTreeClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLDecisionTreeClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLDecisionTreeRegressor.model(MLDecisionTreeRegressor)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLDecisionTreeRegressor) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLDecisionTreeRegressor) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLLinearRegressor.model(MLLinearRegressor)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLLinearRegressor) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLLinearRegressor) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLLogisticRegressionClassifier.model(MLLogisticRegressionClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLLogisticRegressionClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLLogisticRegressionClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLRandomForestClassifier.model(MLRandomForestClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLRandomForestClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLRandomForestClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLRandomForestRegressor.model(MLRandomForestRegressor)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLRandomForestRegressor) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLRandomForestRegressor) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
    }
}
#endif
