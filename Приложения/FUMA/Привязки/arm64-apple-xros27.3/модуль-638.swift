// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreML
import CreateML
import Foundation

extension КаталогAPI {
    mutating func модуль638() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CreateML.MLBoostedTreeClassifier.model(MLBoostedTreeClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLBoostedTreeClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLBoostedTreeClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLBoostedTreeRegressor.model(MLBoostedTreeRegressor)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLBoostedTreeRegressor) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLBoostedTreeRegressor) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLDataValue.MultiArrayType.init(CoreML.MLMultiArray)", "MLDataValue.MultiArrayType", "{ MLDataValue.MultiArrayType($0) } as @MainActor @Sendable (CoreML.MLMultiArray) -> MLDataValue.MultiArrayType", { MLDataValue.MultiArrayType($0) } as @MainActor @Sendable (CoreML.MLMultiArray) -> MLDataValue.MultiArrayType, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLDataValue.MultiArrayType.mlMultiArray(MLDataValue.MultiArrayType)", "CoreML.MLMultiArray", "{ $0.mlMultiArray } as @MainActor @Sendable (MLDataValue.MultiArrayType) -> CoreML.MLMultiArray", { $0.mlMultiArray } as @MainActor @Sendable (MLDataValue.MultiArrayType) -> CoreML.MLMultiArray, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLDecisionTreeClassifier.model(MLDecisionTreeClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLDecisionTreeClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLDecisionTreeClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLDecisionTreeRegressor.model(MLDecisionTreeRegressor)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLDecisionTreeRegressor) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLDecisionTreeRegressor) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLHandActionClassifier.model(MLHandActionClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLHandActionClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLHandActionClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLHandPoseClassifier.model(MLHandPoseClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLHandPoseClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLHandPoseClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLImageClassifier.model(MLImageClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLImageClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLImageClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLLinearRegressor.model(MLLinearRegressor)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLLinearRegressor) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLLinearRegressor) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLLogisticRegressionClassifier.model(MLLogisticRegressionClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLLogisticRegressionClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLLogisticRegressionClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLRandomForestClassifier.model(MLRandomForestClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLRandomForestClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLRandomForestClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLRandomForestRegressor.model(MLRandomForestRegressor)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLRandomForestRegressor) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLRandomForestRegressor) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLSoundClassifier.model(MLSoundClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLSoundClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLSoundClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
        добавить("CreateML.MLTextClassifier.model(MLTextClassifier)", "CoreML.MLModel", "{ $0.model } as @MainActor @Sendable (MLTextClassifier) -> CoreML.MLModel", { $0.model } as @MainActor @Sendable (MLTextClassifier) -> CoreML.MLModel, зависимости: ["CoreML"], главныйАктор: true)
    }
}
